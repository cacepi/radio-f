;;; radio-f-mdr.el --- MDR plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Thu 1 Oct 26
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
;; MDR plugin for Radio F: 26 Stations.
;;
;; Uses the ARD Audiothek API for JSON metadata.


;;; Code:

;; == PLISTS ============

(defconst radio-f--mdr-carrier
  '(:native "Mitteldeutscher Rundfunk"
    :carrier mdr
    :api radio-f--mdr-api-url
    :processor radio-f--mdr-processor
    :l1-stream radio-f--mdr-l1-stream
    :l2-stream radio-f--mdr-l2-stream)
  "Metadata for the MDR carrier.")

(defconst radio-f--mdr-stations
  '((mdr-aktuell
     :name "MDR Aktuell" :id "mdraktuell"
     :station "0" :l2-id "284340" :bitrate "high"
     :publisher "3e6537f312b8ee7e" :livestream "f6796de5b1812b75")
    (mdr-jump
     :name "MDR Jump" :id "mdrjump"
     :station "0" :l2-id "284320" :bitrate "high"
     :publisher "3e6537f312b8ee7e" :livestream "4ce6861c20c7af36")
    (mdr-klassik
     :name "MDR Klassik" :id "mdrklassik"
     :station "0" :l2-id "284350" :bitrate "high"
     :publisher "3e6537f312b8ee7e" :livestream "a4a713490dda3905")
    (mdr-kultur
     :name "MDR Kultur" :id "mdrkultur"
     :station "0" :l2-id "284310" :bitrate "high"
     :publisher "3e6537f312b8ee7e" :livestream "4127500380e33b19")
    (mdr-kultur-konzerte
     :name "MDR Kultur Konzerte *" :carrier mdr
     :station "0" :l2-id "284311" :bitrate "high"
     :publisher "3e6537f312b8ee7e" :livestream "746477d13d92a028")
    (mdr-sorbische
     :name "MDR Serbian" :id "mdrsachsensorb"
     :station "0" :l2-id "990100" :bitrate "high"
     :publisher "4a35b75753f10416" :livestream "79e67262b85dca0a")
    (mdr-dresden
     :name "MDR Dresden" :id "mdrsachsendd"
     :station "0" :l2-id "284280" :bitrate "high"
     :publisher "4a35b75753f10416" :livestream "2c2ba1a9a224a773")
    (mdr-bautzen
     :name "MDR Bautzen" :id "mdrsachsenbz"
     :station "1" :l2-id "284280" :bitrate "high"
     :publisher "4a35b75753f10416" :livestream "9debbd83e147166b")
    (mdr-chemnitz
     :name "MDR Chemnitz" :id "mdrsachsenc"
     :station "2" :l2-id "284280" :bitrate "high"
     :publisher "4a35b75753f10416" :livestream "3a761199dd060810")
    (mdr-leipzig
     :name "MDR Leipzig" :id "mdrsachsenl"
     :station "3" :l2-id "284280" :bitrate "high"
     :publisher "4a35b75753f10416" :livestream "5a836d887c2c437a")
    (mdr-magdeburg
     :name "MDR Magdeburg" :id "mdrsachsenanhaltmd"
     :station "0" :l2-id "284290" :bitrate "high"
     :publisher "08c556bcfa1b3285" :livestream "acab5d4e5c36577d")
    (mdr-dessau
     :name "MDR Dessau" :id "mdrsachsenanhaltde"
     :station "1" :l2-id "284290" :bitrate "high"
     :publisher "08c556bcfa1b3285" :livestream "6e9099353f695ea7")
    (mdr-halle
     :name "MDR Stendal" :id "mdrsachsenanhalthal"
     :station "2" :l2-id "284290" :bitrate "high"
     :publisher "08c556bcfa1b3285" :livestream "1f6dbcb634b580d3")
    (mdr-stendal
     :name "MDR Stendal" :id "mdrsachsenanhaltsdl"
     :station "3" :l2-id "284290" :bitrate "high"
     :publisher "08c556bcfa1b3285" :livestream "0a5a98a41ef6c259")
    (mdr-sputnik
     :name "MDR Sputnik *" :carrier mdr
     :station "0" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "cb686e1bbd1c9adb"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-firstplay
     :name "MDR Sputnik Firstplay *" :carrier mdr
     :station "3" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "a2524d96ebbd663e"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-rock
     :name "MDR Sputnik Rock *" :carrier mdr
     :station "1" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "163f07b378c75798"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-club
     :name "MDR Sputnik Club *" :carrier mdr
     :station "2" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "d68a29a554c58ef7"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-popkult
     :name "MDR Sputnik Popkult *" :carrier mdr
     :station "4" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "eee1e451f4894828"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-roboton
     :name "MDR Sputnik Roboton *" :carrier mdr
     :station "5" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "62d470446f2156a1"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-sputnik-soundcheck
     :name "MDR Sputnik Soundcheck *" :carrier mdr
     :station "6" :l2-id "284330" :bitrate "high"
     :publisher "b047738ae6c45914" :livestream "373253aafb6675d7"
     :l1-stream radio-f--mdr-l2-stream
     :l2-stream nil)
    (mdr-thuringen-mitte
     :name "MDR Thüringen Mitte" :id "mdrthueringenmwth"
     :station "0" :l2-id "284300" :bitrate "high"
     :publisher "775651b61cfa02a1" :livestream "4fe4449ee498fb97")
    (mdr-thuringen-ost
     :name "MDR Thüringen Ost" :id "mdrthueringenoth"
     :station "1" :l2-id "284300" :bitrate "high"
     :publisher "775651b61cfa02a1" :livestream "e8edfa26cfa9661a")
    (mdr-thuringen-north
     :name "MDR Thüringen Nord" :id "mdrthueringennth"
     :station "2" :l2-id "284300" :bitrate "high"
     :publisher "775651b61cfa02a1" :livestream "ebf2dcd2050be8e5")
    (mdr-thuringen-sud
     :name "MDR Thüringen Süd" :id "mdrthueringensth"
     :station "3" :l2-id "284300" :bitrate "high"
     :publisher "775651b61cfa02a1" :livestream "7d089b005b4c2db3")
    (mdr-tweens
     :name "MDR Tweens *" :carrier mdr
     :station "0" :l2-id "991101" :bitrate "high"
     :publisher "7a96971f9ce005ad" :livestream "823dcb1b2033a30c"))
  "Station-specific metadata for MDR.")


;; == API URL ==========

(defconst radio-f--mdr-api-url
  "https://api.ardaudiothek.de/graphql?query=query%20MediaCollectionPermanentLivestreamsQuery(%24id%3AString!)%7BpermanentLivestream(id%3A%24id)%7BmediaCollection(v%3AV6A)%7D%7D&variables=%7B%22id%22%3A%22urn%3Aard%3Apermanent-livestream%3A<<livestream>>%22%7D"
  "Template to submit a GraphQL query for MDR web/radio streams")


;; == WEB URL ===========

(defconst radio-f--mdr-www-url
  "https://www1.mdr.de/radio/<<mdr-id>>/index.html"
  "URL template for WDR station home pages.")


;; == STREAM URLS =======

(defconst radio-f--mdr-l1-stream ;; AAC, 192kbps
  "https://mdr-radio.ard-mcdn.de/mdr/radio/<<id>>/hls/master.m3u8"
  "Template for MDR Level One audio stream playback.")

(defconst radio-f--mdr-l2-stream ;; MP3
  "https://mdr-<<l2-id>>-<<station>>.sslcast.mdr.de/mdr/<<l2-id>>/<<station>>/mp3/<<bitrate>>/stream.mp3"
  "Template for MDR Level Two audio stream playback.")


;; == PROCESSOR =================================

(defun radio-f--mdr-processor (data station)
  "Process MDR Web DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (root (cdr (assoc "data" data)))
         (stream (cdr (assoc "permanentLivestream" root)))
         (media (cdr (assoc "mediaCollection" stream)))
         (meta (cdr (assoc "meta" media)))
         (images (cdr (assoc "images" meta)))
         (now (aref images 1))
         (artist (cdr (assoc "title" meta)))
         (title (cdr (assoc "clipSourceName" meta)))
         (start (floor (float-time)))
         (end (floor (float-time)))
         (visual-url (cdr (assoc "url" now)))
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


(provide 'radio-f-mdr)

;;; radio-f-mdr.el ends here
