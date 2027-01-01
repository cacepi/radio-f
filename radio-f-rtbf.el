;;; radio-f-rtbf.el --- RTBF plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sun 27 Sep 26
;; Keywords: hypermedia, network, streaming, radio, Belgium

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
;; RTBF (Belgium) plugin for Radio F: 23 stations.
;;
;; RTBF, alone amongst all the carriers in Radio F, plays little promo tags
;; for the carrier every time when opening a stream, which might run anywhere
;; from a few seconds to two minutes.  Or sometimes it's just a different
;; station from the one you selected altogether.  It's... interesting.
;;
;; VRT, the Flanders/Flemish carrier for Belgium, will probably not be
;; implemented.  Their JSON is contained within the HTTP headers of each
;; request, and the request itself changes with not only each station in
;; VRT, but with each program airing on that station. With 17 stations and
;; web streams, plus dozens of programs per station/stream, adding VRT
;; would probably take more work than all the other stations of Radio F
;; combined.
;;


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rtbf-carrier
  '(:native "Radio-télévision belge de la Communauté française"
    :carrier rtbf
    :api radio-f--rtbf-api-url
    :www radio-f--rtbf-www-url
    :processor radio-f--rtbf-processor
    :l1-stream radio-f--rtbf-l1-stream
    :timer 30)
  "Metadata for the RTBF carrier.")

(defconst radio-f--rtbf-stations
  '((rtbf-lapremiere
     :name "RTBF La Première" :id "lapremiere"
     :radio-id "lapremiere/aac-128"
     :visual "assets/rtbf/rtbf-1ere.webp")
    (rtbf-classic21
     :name "RTBF Classic 21" :id "classic21"
     :radio-id "classic21/aac-128"
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-60s
     :name "RTBF Classic 21 60s Web" :id "classic21_60"
     :web-id "c21-60s/mp3-128" :service "21"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-70s
     :name "RTBF Classic 21 70s Web" :id "classic21_70"
     :web-id "c21-70s/mp3-128" :service "22"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-80s
     :name "RTBF Classic 21 80s Web" :id "classic21_80"
     :web-id "c21-80s/mp3-128" :service "20"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-newwave
     :name "RTBF Classic 21 New Wave Web" :id "classic21_newwave"
     :web-id "c21-80nw/mp3-128" :service "148"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-90s
     :name "RTBF Classic 21 90s Web" :id "classic21_90"
     :web-id "c21-90s/mp3-128" :service "90"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-blues
     :name "RTBF Classic 21 Blues Web" :id "classic21_blues"
     :web-id "c21-blues/mp3-128" :service "200"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-live
     :name "RTBF Classic 21 Live Web" :id "classic21_live"
     :web-id "c21-live/mp3-128" :service "1107"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-metal
     :name "RTBF Classic 21 Metal Web" :id "classic21_metal"
     :web-id "c21-metal/mp3-128" :service "29"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-njr
     :name "RTBF Classic 21 80s Web" :id "classic21_njr"
     :web-id "c21-njr/mp3-128" :service "27"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-66
     :name "RTBF Classic 21 Route 66 Web" :id "classic21_66"
     :web-id "c21-66/mp3-128" :service "201"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-soul
     :name "RTBF Classic 21 Soul Web" :id "classic21_soul"
     :web-id "c21-soul/mp3-128" :service "26"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-classic21-underground
     :name "RTBF Classic 21 Soul Web" :id "classic21_underground"
     :web-id "c21-under/mp3-128" :service "19"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/rtbf-classic21.webp")
    (rtbf-vivacite
     :name "RTBF 2" :id "vivacite"
     :radio-id "viva-bxl/aac-128"
     :visual "assets/rtbf/rtbf-vivacite.webp")
    (rtbf-tipik
     :name "RTBF Tipik" :id "tipik"
     :radio-id "tipik/aac-128"
     :visual "assets/rtbf/rtbf-tipik.webp")
    (rtbf-tipik-a-lancienne
     :name "RTBF á L'ancienne Web" :id "tipik-a-l-ancienne"
     :web-id "tipik-al/mp3-128"
     :processor radio-f--rtbf-web-processor
     :stream radio-f--rtbf-web-l1-stream
     :visual "assets/rtbf/tipik-a-lancienne.webp")
    (rtbf-musiq3
     :name "RTBF Musiq3" :id "musiq3"
     :radio-id "musiq3/aac-256"
     :visual "assets/rtbf/rtbf-musiq3.webp")
    (rtbf-musiq3-baroque
     :name "RTBF Musiq3 Baroque" :id "musiq3-baroque"
     :radio-id "m3-bar/mp3-192"
     :visual "assets/rtbf/rtbf-musiq3.webp")
    (rtbf-musiq3-jazz
     :name "RTBF Musiq3 Jazz" :id "musiq3_jazz"
     :radio-id "m3-jazz/mp3-192"
     :visual "assets/rtbf/rtbf-musiq3.webp")
    (rtbf-musiq3-romantique
     :name "RTBF Musiq3 Top du Classique" :id "musiq3_romantique"
     :radio-id "m3-rom/mp3-192"
     :visual "assets/rtbf/rtbf-musiq3.webp")
    (rtbf-tarmac
     :name "RTBF Tarmac" :id "tarmac-premium"
     :radio-id "tarmac/aac-128"
     :visual "assets/rtbf/rtbf-tarmac.webp")
    (rtbf-jam
     :name "RTBF JAM" :id "JAM"
     :radio-id "jam/aac-128"
     :visual "assets/rtbf/rtbf-jam.webp"))
  "Station-specific metadata for RTBF.")

;; == API URLS ==========

(defconst radio-f--rtbf-api-url
  "https://bff-service.rtbf.be/radioplayer/v1/threads?keys=<<id>>"
  "Template to retrieve metadata for RTBF streams")

(defconst radio-f--rtbf-www-url
  "https://www.rtbf.be/radio/<<id>>"
  "URL template for RTBF station home pages.")


;; == STREAM URLS =======

(defconst radio-f--rtbf-l1-stream ;; AAC, 128kbps
  "https://radio.rtbf.be/<<radio-id>>"
;;  https://radio.rtbf.be/viva-bxl/aac-128/rp-web?=&&___cb=744445745983065
  "Template used to return a Level One audio stream for playback.")

(defconst radio-f--rtbf-web-l1-stream ;; MP3, 128kpbs
  "https://radio.rtbf.be/<<web-id>>/rp-web"
  "Template used to return a Level One web audio stream for playback.")


;; == PROCESSORS ================================

(defun radio-f--rtbf-processor (data station)
  "Process RTBF Radio DATA for STATION."
  (let* ((name (plist-get station :name))
         (data (cdr (assoc "data" data)))
         (now (aref data 0))
         (artist (cdr (assoc "artist" now)))
         (title (cdr (assoc "title" now)))
         (start
          (time-convert
           (date-to-time
            (cdr (assoc "startStamp" now)))
           'integer))
         (duration (cdr (assoc "duration" now)))
         (length (/ 1000 duration))
         (end (+ duration start))
         (visual-url (cdr (assoc "image" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,visual-url))))

(defun radio-f--rtbf-web-processor (data station)
  "Process RTBF Web DATA for STATION."
  (let* ((name (plist-get station :name))
         (data (cdr (assoc "data" data)))
         (now (aref data 0))
         (artist (cdr (assoc "artist" now)))
         (title (cdr (assoc "title" now)))
         (start
          (time-convert
           (date-to-time
            (cdr (assoc "startStamp" now)))
           'integer))
         (duration (cdr (assoc "duration" now)))
         (length (/ 1000 duration))
         (end (+ length start))
         (visual-url (cdr (assoc "image" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,visual-url))))

(provide 'radio-f-rtbf)
