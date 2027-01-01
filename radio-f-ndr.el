;;; radio-f-ndr.el --- NDR plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sat 3 Oct 26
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
;; Norddeutscher Rundfunk plugin for Radio F: 29 Stations.
;;
;; Uses the ARD Audiothek API for JSON metadata.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--ndr-carrier
  '(:native "Norddeutscher Rundfunk"
    :carrier ndr
    :api radio-f--ndr-api-url
    :processor radio-f--ard-ndr-processor
    :l1-stream radio-f--ndr-l1-stream
    :l1-stream radio-f--ndr-l2-stream
    :www radio-f--ndr-www-url
    :timer 30)
  "Metadata for the NDR carrier.")

(defconst radio-f--ndr-stations
  '((ndr-joy
     :name "NDR Joy" :id "njoy"
     :station "njoy" :l2-id "live" :bitrate "128"
     :www "https://www.n-joy.de"
     :api radio-f--ndr-web-api-url
     :processor radio-f--ndr-processor)
    (ndr1-niedersachsen
     :name "NDR 1 Niedersachsen" :id "ndsh" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/hannover" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "35d58c92414a0bdf")
    (ndr1-lueneburg
     :name "NDR 1 ND Lüneburg" :id "ndslg" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/lueneburg" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "cdfb629e6d74d6b9")
    (ndr1-braunschweig
     :name "NDR 1 ND Braunschweig" :id "ndsbs" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/braunschweig" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "309a63d8eb8db7c4")
    (ndr1-lueneburg
     :name "NDR 1 ND Lüneburg" :id "ndslg" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/lueneburg" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "cdfb629e6d74d6b9")
    (ndr1-oldenburg
     :name "NDR 1 ND Oldenburg" :id "ndsol" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/oldenburg" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "acffae8b251926bc")
    (ndr1-osnabrueck
     :name "NDR 1 ND Osnabrück" :id "ndsos" :web "ndr1niedersachsen"
     :station "ndr1" :l2-id "niedersachsen/osnabrueck" :bitrate "128"
     :publisher "b46fc2df522ea8f4" :livestream "4d5f7532bafe061e")
    (ndr1-mv
     :name "NDR 1 MV Radio" :id "ndr1mvsn" :web "radiomv"
     :station "ndr1" :l2-id "radiomv/schwerin" :bitrate "128"
     :publisher "3a4d86a6a6521f9e" :livestream "c1cd0fe5ce98f4c5")
    (ndr1-mv-neu
     :name "NDR 1 MV Neubrandenburg" :id "ndr1mvneu" :web "radiomv"
     :station "ndr1radiomv" :l2-id "neubrandenburg" :bitrate "128"
     :publisher "3a4d86a6a6521f9e" :livestream "c8520f77efc57e7c")
    (ndr1-mv-schwerin
     :name "NDR 1 MV Schwerin" :id "ndr1mvsn" :web "radiomv"
     :station "ndr1radiomv" :l2-id "schwerin" :bitrate "128"
     :publisher "3a4d86a6a6521f9e" :livestream "d1d237658975e8e0")
    (ndr1-mv-greifswald
     :name "NDR 1 MV Greifswald" :id "ndr1mvhgw" :web "radiomv"
     :station "ndr1radiomv" :l2-id "greifswald" :bitrate "128"
     :publisher "3a4d86a6a6521f9e" :livestream "f6cbbe4ddcb7e8f0")
    (ndr1-mv-rostok
     :name "NDR 1 MV Neubrandenburg" :id "ndr1mvhro" :web "radiomv"
     :station "ndr1radiomv" :l2-id "neubrandenburg" :bitrate "128"
     :publisher "3a4d86a6a6521f9e" :livestream "52918ccca3515d06")
    (ndr1-wn
     :name "NDR 1 Welle Nord" :id "ndr1wnki" :web "wellenord"
     :station "ndr1wellenord" :l2-id "kiel" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "bd09114d50ce6b4a")
    (ndr1-wn-norderstedt
     :name "NDR 1 WN Norderstedt" :id "ndr1wnno" :web "wellenord"
     :station "ndr1wellenord" :l2-id "norderstedt" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "e98adaf7509fbeb7")
    (ndr1-wn-heide
     :name "NDR 1 WN Heide" :id "ndr1wnhei" :web "wellenord"
     :station "ndr1wellenord" :l2-id "heide" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "dd6cf17c0b068270")
    (ndr1-wn-luebeck
     :name "NDR 1 WN Lübeck" :id "ndr1wnhl" :web "wellenord"
     :station "ndr1wellenord" :l2-id "luebeck" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "6a5a2154312ea332")
    (ndr1-wn-kiel
     :name "NDR 1 WN Kiel" :id "ndr1wnki" :web "wellenord"
     :station "ndr1wellenord" :l2-id "kiel" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "e47906b4a27aa0d6")
    (ndr1-wn-flensburg
     :name "NDR 1 WN Flensburg" :id "ndr1wnfl" :web "wellenord"
     :station "ndr1wellenord" :l2-id "flensburg" :bitrate "128"
     :publisher "78bd674d0fb8290d" :livestream "5457f371b860dfee")
    (ndr-903
     :name "NDR 90.3" :id "ndr903" :web "903"
     :station "ndr903" :l2-id "hamburg" :bitrate "128"
     :publisher "bfac4571f58672b8" :livestream "ce6aa75693f78329")
    (ndr2
     :name "NDR 2" :id "ndr2nds" :web "ndr2"
     :station "ndr2" :l2-id "niedersachsen" :bitrate "128"
     :publisher "f97415cfe886b5cb" :livestream "46e18472bad358fe")
    (ndr2-mecklenburg
     :name "NDR 2 Mecklenburg-Vorpommern" :id "ndr3mv" :web "ndr2"
     :station "ndr2" :l2-id "mecklenburgvorpommern" :bitrate "128"
     :publisher "f97415cfe886b5cb" :livestream "c2385aaccb2e88bc")
    (ndr2-hamburg
     :name "NDR 2 Hamburg" :id "ndr2hhh" :web "ndr2"
     :station "ndr2" :l2-id "hamburg" :bitrate "128"
     :publisher "f97415cfe886b5cb" :livestream "56d71679a77b2ca9")
    (ndr2-niedersachsen
     :name "NDR 2 Niedersachsen" :id "ndr2nds" :web "ndr2"
     :station "ndr2" :l2-id "niedersachsen" :bitrate "128"
     :publisher "f97415cfe886b5cb" :livestream "4a43e59ecf66f121"
     :api radio-f--ard-programm-api-url)
    (ndr2-schleswig
     :name "NDR 2 Schleswig-Holstein" :id "ndr2sh" :web "ndr2"
     :station "ndr2" :l2-id "schleswigholstein" :bitrate "128"
     :publisher "f97415cfe886b5cb" :livestream "36789bfc00f26ddb"
     :api radio-f--ard-programm-api-url)
    (ndr-info
     :name "NDR Info" :id "ndr1wnki" :web "info"
     :station "ndrinfo" :l2-id "live" :bitrate "128"
     :publisher "a7c07cd7a995ed8c" :livestream "c98844993c223701"
     :api radio-f--ard-programm-api-url)
    (ndr-info-spezial
     :name "NDR Info Spezial" :id "ndr1wnki" :web "nachrichten/info/infospezial"
     :station "ndrinfospezial" :l2-id "live" :bitrate "128"
     :publisher "a7c07cd7a995ed8c" :livestream "eab4bb45b27304de"
     :api radio-f--ard-programm-api-url)
    (ndr-schlager
     :name "NDR Schlager" :id "ndrschlager" :web "ndrschlager"
     :station "ndrschlager" :l2-id "live" :bitrate "128"
     :processor radio-f--ndr-processor)
    (ndr-kultur
     :name "NDR Kultur" :id "ndr1wnki" :web "ndrkultur"
     :station "ndrkultur" :l2-id "live" :bitrate "256"
     :publisher "e5309d3c007fdb1f" :livestream "f342bfa63207cc0b"
     :api radio-f--ard-programm-api-url)
    (ndr-blue
     :name "NDR Blue" :id "ndr1wnki" :web "ndrblue"
     :station "ndrblue" :l2-id "live" :bitrate "128"
     :publisher "318e010801fac5d2" :livestream "a9272427b14514f5"
     :api radio-f--ard-programm-api-url))
  "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--ndr-web-api-url
  "https://www.ndr.de/public/radioplaylists/<<id>>.json"
  "Template to retrieve metadata for NDR Schlager.")

(defconst radio-f--ndr-api-url
  "https://programm-api.ard.de/radio/api/channel/urn:ard:permanent-livestream:<<livestream>>?pastHours=0.2"
  "Template to retrieve metadata for stations supported
through the ARD Programm API.")

(defconst radio-f--ard-programm-api-url
  "https://programm-api.ard.de/radio/api/channel/urn:ard:permanent-livestream:<<livestream>>?pastHours=0.2"
  "Template to retrieve metadata for stations supported
through the ARD Programm API.")

(defconst radio-f--ndr-www-url
  "https://www.ndr.de/<<web>>"
  "URL template for NDR station home pages.")


;; == STREAM URLS =======
;;  "http://streaming01.ndr-online.de/<<id>>_2.m3u"

(defconst radio-f--ndr-l1-stream ;; MP3, 128kbps
  "https://ndr-radio.ard-mcdn.de/ndr/radio/<<id>>/hls/master.m3u8"
  "Template for NDR Level One audio stream playback.")

(defconst radio-f--ndr-l2-stream ;; MP3, 128
  "https://icecast.ndr.de/ndr/<<station>>/<<l2-id>>/mp3/<<bitrate>>/stream.mp3"
  "Template for NDR Level Two audio stream playback.")

(defconst radio-f--ndr-dasding-l1-stream
"https://ndr-radio.ard-mcdn.de/ndr/radio/<<station>><<id>>/hls/master.m3u8"
  "Template for NDR DASDING Level Two audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--ard-ndr-processor (data station)
  "Process NDR JSON DATA provided by ARD Audiothek for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (root (cdr (assoc "events" data)))
         (now (aref root 0))
         (image (cdr (assoc "image" now)))
         (credits (cdr (assoc "title" now)))
         (artist (cdr (assoc "short" credits)))
         (title (cdr (assoc "subTitle" credits)))
         (start
          (time-convert
           (date-to-time
            (cdr (assoc "startDate" now)))
           'integer))
         (end
          (time-convert
           (date-to-time
            (cdr (assoc "endDate" now)))
           'integer))
         (visual-url (cdr (assoc "contentUrl" image)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,visual-url))))

(defun radio-f--ndr-processor (data station)
  "Process NDR JSON DATA provided by ARD Audiothek for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (now data)
         (item-id (cdr (assoc "song_now_cover" now)))
         (artist (cdr (assoc "song_now_interpret" now)))
         (title (cdr (assoc "song_now_title" now)))
         (start (floor (float-time)))
         (end (floor (float-time))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,(format
                     "https://www.ndr.de/public/radioplaylists/coverimages/%s_600x600.jpg"
                     (cdr (assoc "song_now_cover" now)))))))


(provide 'radio-f-ndr)

;;; radio-f-ndr.el ends here
