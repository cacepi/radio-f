;;; radio-f-sr.el --- SR plugin for Radio F -*- lexical-binding: t; -*-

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
;; Saarländischer Rundfunk plugin for Radio F: 5 Stations.
;;
;; Uses the ARD Audiothek API for JSON metadata.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--sr-carrier
  '(:native "Saarländischer Rundfunk"
    :carrier sr
    :api radio-f--sr-api-url
    :l1-stream radio-f--sr-l1-stream
    :l2-stream radio-f--sr-l2-stream
    :www radio-f--sr-www-url
    :processor radio-f--sr-processor
    :timer 30)
"Metadata for the SR carrier.")

(defconst radio-f--sr-stations
  '((sr1
     :name "SR1" :id "sr1"
     :publisher "a356f04cfb71fa39" :livestream "cdfb629e6d74d6b9")
    (sr2-kultur
     :name "SR2 Kultur" :id "sr2"
     :publisher "6447d270014fa18c" :livestream "52bf2bc463ac2d9e")
    (sr3
     :name "SR3" :id "sr3"
     :publisher "26b7339ba8a5971f" :livestream "5e122c7ec0fff216")
    (sr-antenne-saar
     :name "SR AntenneSaar" :id "antennesaar"
     :publisher "e1f0ae128d06d731" :livestream "04614d75c1e32de8")
    (sr-dasding
     :name "DASDING vom SR" :id "ud"
     :publisher "8b44e3ee32398edd" :livestream "639c5e8d1e3fdbca"
     :l1-stream radio-f--sr-dasding-l1-stream
     :l2-stream nil))
  "Station-specific metadata for the SR carrier.")


;; == API URLS ==========

(defconst radio-f--ard-organizations
  "https://api.ardaudiothek.de/organizations"
  "URL providing JSON metadata for all SR stations.  Used for
development purposes.")

(defconst radio-f--sr-api-url
  "https://programm-api.ard.de/radio/api/channel/urn:ard:permanent-livestream:<<livestream>>?pastHours=0.2"
  "Template to retrieve metadata from all supported carriers through
the ARD Audiothek API.")

(defconst radio-f--sr-www-url
  "https://www.sr.de/sr/<<id>>/index.html"
  "URL template for SWR station home pages.")


;; == STREAM URLS =======

(defconst radio-f--sr-l1-stream ;; MP3, 128kbps
  "http://streaming01.sr-online.de/<<id>>_2.m3u"
  "Template used to return a Level One audio stream for playback.")

(defconst radio-f--sr-l2-stream ;; MP3, 56kbps
  "http://streaming01.sr-online.de/<<id>>_1.m3u"
  "Template used to return a Level Two audio stream for playback.")

(defconst radio-f--sr-dasding-l1-stream
  "https://sr-radio.ard-mcdn.de/sr/radio/dasding/hls/master.m3u8"
  "Template used to return a Level One audio stream for playback.")


;; == PROCESSORS ================================

(defun radio-f--sr-processor (data station)
  "Process SR JSON DATA provided by ARD Audiothek for STATION."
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

(provide 'radio-f-sr)

;; radio-f-sr.el ends here
