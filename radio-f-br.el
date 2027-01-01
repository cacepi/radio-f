;;; radio-f-br.el --- Bayerischer Rundfunks plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sun 06 Sep 26
;; Keywords: hypermedia, network, streaming, radio, Germany

;; This file is NOT part of Emacs.


;; Copyright (C) 2026,2027 Jason Martens.
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License version 3, as
;; published by the Free Software Foundation.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


;;; Commentary:
;;
;; Bayerischer Rundfunks plugin for Radio F: 11 Stations.
;;
;; Bayerischer Rundfunks was finished before I discovered the ARD Mediathek
;; API, so this carrier uses the home-grown BR API.  Witness the nightmare
;; that is GraphQL queries.


;;; Code:


;; == STATION PLIST =====

(defconst radio-f--br-carrier
  '(:native "Bayerischer Rundfunks"
    :carrier br
    :api radio-f--br-api-url
    :l1-stream radio-f--br-l1-stream
    :l2-stream radio-f--br-l2-stream
    :l3-stream radio-f--br-l3-stream
    :www radio-f--br-www-url
    :processor radio-f--br-processor
    :timer 20)
  "Carrier metadata for Bayerischer Rundfunks.")

(defconst radio-f--br-stations
  '((b1obb
     :name "Bayern 1 Oberbayern" :metadata br :stream br
     :id "bayern1" :br-l1-stream-id "b1obb"
     :br-l2-stream-id "br1/obb" :br-l2-bitrate "128")
    (b1schw
     :name "Bayern 1 Schwaben" :metadata br :stream br
     :id "bayern1" :br-l1-stream-id "b1schw"
     :br-l2-stream-id "br1/schwaben" :br-l2-bitrate "128")
    (b1franken
     :name "Bayern 1 Franken" :metadata br :stream br
     :id "bayern1" :br-l1-stream-id "b1franken"
     :br-l2-stream-id "br1/franken" :br-l2-bitrate "128")
    (b1main
     :name "Bayern 1 Mainfranken" :metadata br :stream br
     :id "bayern1" :br-l1-stream-id "b1main"
     :br-l2-stream-id "br1/mainfranken" :br-l2-bitrate "128")
    (b1nbopf
     :name "Bayern 1 Niederbayern/Oberpfalz" :metadata br :stream br
     :id "bayern1" :br-l1-stream-id "b1nbopf"
     :br-l2-stream-id "br1/nbopf" :br-l2-bitrate "128")
    (bayern2
     :name "Bayern 2" :metadata br :stream br
     :id "bayern2" :br-l1-stream-id "b2"
     :br-l2-stream-id "br2" :br-l2-bitrate "128")
    (bayern3
     :name "Bayern 3" :metadata br :stream br
     :id "bayern3" :br-l1-stream-id "b3"
     :br-l2-stream-id "br3" :br-l2-bitrate "128")
    (br24
     :name "BR 24" :metadata br :stream br
     :id "br24" :br-l1-stream-id "br24"
     :br-l2-stream-id "br24" :br-l2-bitrate "128")
    (br-klassik
     :name "Bayern Klassik" :metadata br :stream br
     :id "br-klassik" :br-l1-stream-id "brklassik"
     :br-l2-stream-id "brklassik" :br-l2-bitrate "256")
    (br-schlager
     :name "Bayern Schlager" :metadata br :stream br
     :id "br-schlager" :br-l1-stream-id "brschlager"
     :br-l2-stream-id "brschlager" :br-l2-bitrate "128")
    (br-heimat
     :name "Bayern Heimat" :metadata br :stream br
     :id "br-heimat" :br-l1-stream-id "brheimat"
     :br-l2-stream-id "brheimat" :br-l2-bitrate "128"))
  "Station-specific metadata for Bayerischer Rundfunks.")


;; == API URLS ==========

(defconst radio-f--ard-organizations
  "https://api.ardaudiothek.de/organizations"
  "URL providing JSON metadata for all ARD stations.  Used for
development purposes.")

(defconst radio-f--br-api-url
  "https://brradio.br.de/radio/v4?query=query+broadcastService($stationSlug:String!){audioBroadcastService(slug:$stationSlug){...on+AudioBroadcastService{id+dvbServiceId+name+slug+fallbackTeaserImage{url}trackingInfos{pageVars+mediaVars}...on+MangoBroadcastService{webcamUrls...jumpMarkers}epg(slots:[CURRENT]){broadcastEvent{trackingInfos{pageVars+mediaVars}...eventStartEnd+items{...audioElement...on+NewsElement{author}...on+MusicElement{performer+composer}}excludedTimeRanges{start+end}publicationOf{...eventMetadata+defaultTeaserImage{url}...on+MangoProgramme{canonicalUrl+title+kicker}}}}description+url}}}fragment+eventMetadata+on+MangoCreativeWorkInterface{id+kicker+title+description}fragment+jumpMarkers+on+MangoBroadcastService{lastNewsDate+lastTrafficDate+lastWeatherDate}fragment+audioElement+on+AudioElement{guid+title+class+start+duration}fragment+eventStartEnd+on+MangoBroadcastEvent{id+start+end}&variables[stationSlug]=<<id>>"
  "Template used to retrieve JSON data from Bayerischer Rundfunks.")


;; == WEB URLS ==========

(defconst radio-f--br-www-url
  "https://br.de/radio/<<id>>"
  "URL Template for BR station home pages.")


;; == STREAM URLS =======

(defconst radio-f--br-l1-stream ;; AAC, 192kbps
  "https://br-radio.ard-mcdn.de/br/radio/<<br-l1-stream-id>>/hls/master.m3u8"
  "Template for BR Level One stream playback.")

(defconst radio-f--br-l2-stream ;; MP3, 128/256kbps
  "https://dispatcher.rndfnk.com/br/<<br-l2-stream-id>>/live/mp3/<<br-l2-bitrate>>/stream.mp3"
  "Template for BR Level Two stream playback.")


;; == PROCESSORS ================================

(defun radio-f--br-processor (data station)
  "Process Bayerischer Rundfunks DATA for STATION."
  ;; Hold on, we got a long way to go...
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (data (cdr (assoc "data" data)))
         (service (cdr (assoc "audioBroadcastService" data)))
         (epg-array (cdr (assoc "epg" service)))
         (array (aref epg-array 0))
         (broadcast (cdr (assoc "broadcastEvent" array)))
         (tracking (cdr (assoc "trackingInfos" broadcast)))
         (now (cdr (assoc "pageVars" tracking)))
         (artist (cdr (assoc "broadcast_service" now)))
         (title (cdr (assoc "title" now)))
         (start
          (time-convert
           (date-to-time
            (cdr (assoc "start" broadcast)))
           'integer))
         (end
          (time-convert
           (date-to-time
            (cdr (assoc "end" broadcast)))
           'integer))
         ;; Like its sister stations, DLF Nova has no UUID
         ;; for JSON objects. Use the same fix as the others.
         (item-id
          (secure-hash
           'sha3-224
           (format "%s|%s|%s|%s" artist title start end)))
         (publication (cdr (assoc "publicationOf" broadcast)))
         (image (cdr (assoc "defaultTeaserImage" publication)))
         (visual-url (cdr (assoc "url" image))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,visual-url))))

(provide 'radio-f-br)

;;; radio-f-br.el ends here
