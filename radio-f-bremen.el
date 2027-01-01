;;; radio-f-bremen.el --- Radio Bremen plugin for Radio F -*- lexical-binding: t; -*-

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
;; Radio Bremen plugin for Radio F: four stations and five web streams.
;;
;; Radio F uses Audiothek API for the web streams to this carrier,
;; as Radio Bremen's API doesn't provide information for those
;; streams.
;;
;; Radio Bremen also doesn't always supply artwork for it programming,
;; and virtually none for individual tracks.  Rather than having
;; intermittent artwork, Radio F supplies its own, so don't delete the
;; "assets" directory or you'll put the juju on the whole carrier.


;;; Code:


;; == STATION PLIST =====

(defconst radio-f--bremen-carrier
  '(:native "Radio Bremen"
    :carrier bremen
    :api radio-f--ajax-bremen-api-url
    :l1-stream radio-f--bremen-l1-stream
    :l2-stream radio-f--bremen-l2-stream
    :www radio-f--bremen-www-url
    :processor radio-f--bremen-processor
    :timer 20)
  "Carrier metadata for Radio Bremen.")

(defconst radio-f--bremen-stations
  '((bremen-eins
     :name "Bremen Eins" :id "bremeneins" :api-tag "startseite-bremen-eins-"
     :publisher "6f3a681040e99d95" :livestream "f26c840eca9f7990"
     :web "bremeneins"
     :visual "assets/bremen/bremen-eins.png")
    (bremen-zwei
     :name "Bremen Zwei" :id "bremenzwei" :api-tag "startseite-bremen-zwei-"
     :publisher "2dca89fbe903ab06" :livestream "f26c840eca9f7990"
     :web "brememzwei"
     :visual "assets/bremen/bremen-zwei.png")
    (bremen-vier
     :name "Bremen Vier" :id "bremenvier" :api-tag "bremenvier-startseite"
     :publisher "52598ef10fe29b22" :livestream "a081291373972e5a"
     :web "bremenvier"
     :visual "assets/bremen/bremen-vier.png")
    (bremen-next
     :name "Bremen Next" :id "bremennext" :api-tag "bremennext-startseite"
     :publisher "fa5a5a1d13706f96" :livestream "31a01c8edf6870b0"
     :web "bremennext"
     :visual "assets/bremen/bremen-next.png")
    ;; These are web-only streams, so they use a different API template
    ;; and processor.
    (bremen-zwei-herz
     :name "Bremen Zwei Herzstücke *"
     :id "webchannel4" :livestream "5cd4b678f6c9b3ba"
     :web "bremenvier"
     :l1-stream radio-f--bremen-web-l1-stream
     :api radio-f--ard-audiothek-api-url
     :processor radio-f--ard-bremen-processor
     :visual "assets/bremen/bremen-zwei.png")
    (bremen-zwei-sounds
     :name "Bremen Zwei Sounds *"
     :id "webchannel7" :livestream "b4884322d2c878c0"
     :web "bremenvier"
     :l1-stream radio-f--bremen-web-l1-stream
     :api radio-f--ard-audiothek-api-url
     :processor radio-f--ard-bremen-processor
     :visual "assets/bremen/bremen-zwei.png")
    (bremen-vier-festival
     :name "Bremen Vier Festival-Channel *"
     :id "webchannel2" :livestream "b77402449ddba998"
     :web "bremenvier"
     :l1-stream radio-f--bremen-web-l1-stream
     :api radio-f--ard-audiothek-api-url
     :processor radio-f--ard-bremen-processor
     :visual "assets/bremen/bremen-vier.png")
    (bremen-vier-dance
     :name "Bremen Vier Tanzt! *"
     :id "webchannel3" :livestream "ef0edf0b4532afca"
     :web "bremenvier"
     :l1-stream radio-f--bremen-web-l1-stream
     :api radio-f--ard-audiothek-api-url
     :processor radio-f--ard-bremen-processor
     :visual "assets/bremen/bremen-vier.png")
    (bremen-vier-zebra
     :name "Bremen Vier Zebra *"
     :id "webchannel8" :livestream "917956f8917024f9"
     :web "bremenvier"
     :l1-stream radio-f--bremen-web-l1-stream
     :api radio-f--ard-audiothek-api-url
     :processor radio-f--ard-bremen-processor
     :visual "assets/bremen/bremen-vier.png"))
  "Station-specific metadata for Radio Bremen.")


;; == API URLS ==========

(defconst radio-f--ard-organizations
  "https://api.ardaudiothek.de/organizations"
  "URL providing JSON metadata to all ARD stations.  Used for
development purposes.")

(defconst radio-f--ard-audiothek-api-url
  "https://api.ardaudiothek.de/graphql?query=query+MediaCollectionPermanentLivestreamsQuery($id:String!){permanentLivestream(id:$id){mediaCollection(v:V6A)}}&variables={\"id\":\"urn:ard:permanent-livestream:<<livestream>>\"}"
  "Template to retrieve metadata for stations supported
through the ARD Audiothek API.")

(defconst radio-f--ard-programm-api-url
  "https://programm-api.ard.de/radio/api/channel/urn:ard:permanent-livestream:<<livestream>>?pastHours=0.2"
  "Template to retrieve metadata for stations supported
through the ARD Programm API.")

(defconst radio-f--ajax-bremen-api-url
  "https://www.<<id>>.de/<<api-tag>>100~ajax_ajaxType-epg.json"
  "Template to retrieve metadata for Radio Bremen.")


;; == WEB URL ==========

(defconst radio-f--bremen-www-url
  "https://<<web>>.de/"
  "URL Template for Radio Bremen station home pages.")


;; == STREAM URLS =======

(defconst radio-f--bremen-l1-stream ;; AAC, 192kbps
  "https://rb-radio.ard-mcdn.de/rb/radio/<<id>>/hls/master.m3u8"
  "Template for Radio Bremen Level One stream playback.")

(defconst radio-f--bremen-l2-stream ;; MP3, 128kbps
  "https://dispatcher.rndfnk.com/ard/rb/<<id>>/live/mp3/128/stream.mp3"
  "Template for Radio Bremen Level Two stream playback.")

;; Web streams have only a single stream; no HLS.
(defconst radio-f--bremen-web-l1-stream ;; MP3, 128kbps
  "https://icecast.radiobremen.de/rb/<<id>>/mp3/128/stream.mp3"
  "Template for Radio Bremen Level Two Web stream playback.")


;; == PROCESSORS ================================

(defun radio-f--bremen-processor (data station)
  "Process Radio Bremen DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (now (cdr (assoc "currentTitle" data)))
         (tracking (cdr (assoc "trackingData" data)))
         (broadcast (cdr (assoc "currentBroadcast" data)))
         (image (cdr (assoc "image" broadcast)))
         (www (radio-f--expand-url
               (radio-f--get-station-page-template station)
               station))
         (item-id (cdr (assoc "id" now)))
         (artist (cdr (assoc "artist" now)))
         (title (cdr (assoc "song" now)))
         (start (cdr (assoc "publicationDate" tracking)))
         (end (cdr (assoc "time" now)))
         ;; The "image" key value is a relative path, not
         ;; a fully-formed URL.
         (visual-url (and image
                          (url-expand-file-name image www))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,visual-url))))

(defun radio-f--ard-bremen-processor (data station)
  "Process Radio Bremen DATA from the ARD Audiothek for STATION."
  (let* ((name (plist-get station :name))
         (root (cdr (assoc "data" data)))
         (stream (cdr (assoc "permanentLivestream" root)))
         (media (cdr (assoc "mediaCollection" stream)))
         (meta (cdr (assoc "meta" media)))
         (images (cdr (assoc "images" meta)))
         (now (aref images 1))
         (artist (cdr (assoc "title" now)))
         (title (cdr (assoc "clipSourceName" meta)))
         (start (floor (float-time)))
         (end (floor (float-time)))
         (visual-url (cdr (assoc "url" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s|%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,visual-url))))

(provide 'radio-f-bremen)

;;; radio-f-bremen.el ends here
