;;; radio-f-err.el --- ERR plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Tue 10 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Estonia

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
;; ERR (Estonia) plugin for Radio F: 19 Stations.
;;
;; Uses an API similar to the BEEB: a single JSON file contains all
;; stations in a separate array, with each array pointing to the endpoint
;; names, artwork, streams, metadata, etc. for a specific station.  Nice!
;;
;; When a carrier is organized as well as this, it's easy to add all the
;; stations very quickly: this only took 25 minutes to do.  Compare that to
;; struggling for days with more abstruse carriers that I could name.
;;
;; Hello, Deutschlandradio!
;;
;; Three stations, three days.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--err-carrier
  '(:native "Eesti Rahvusringhääling"
    :carrier err
    :api radio-f--err-api-url
    :l1-stream radio-f--err-l1-stream
    :www radio-f--err-www-url
    :processor radio-f--err-processor
    :timer 20)
  "Carrier metadata for ERR.")

(defconst radio-f--err-stations
  '((err-vikerraadio
     :name "ERR Vikerraadio" :id "vikerraadio")
    (err-raadio2
     :name "ERR Raadio 2" :id "raadio2")
    (err-klassikraadio
     :name "ERR Klassik Raadio" :id "klassikraadio")
    (err-raadio4
     :name "ERR Raadio 4" :id "raadio4")
    (err-raadiotallinn
     :name "ERR Raadio Tallinn" :id "raadiotallinn")
    (err-r2chill
     :name "ERR R2 Chill" :id "r2chill")
    (err-r2eesti
     :name "ERR R2 Eesti" :id "r2eesti")
    (err-r2pop
     :name "ERR R2 Pop" :id "r2pop")
    (err-r2p
     :name "ERR R2 Rapp" :id "r2p")
    (err-r2rock
     :name "ERR R2 Rock" :id "r2rock")
    (err-r2alternatiiv
     :name "ERR R2 Alternatiiv" :id "r2alternatiiv")
    (err-r2music
     :name "ERR R2 Music" :id "r2music")
    (err-klaraklassik
     :name "ERR Klara Klassik" :id "klaraklassik")
    (err-klarajazz
     :name "ERR Klara Jazz" :id "klarajazz")
    (err-klaranostalgia
     :name "ERR Klara Nostalgia" :id "klaranostalgia")
    (err-klarameditatsioon
     :name "ERR Klara Meditatsioon" :id "klarameditatsioon")
    (err-r4retro
     :name "ERR R4 Retro" :id "r4retro")
    (err-eestiraadio
     :name "ERR Eesti Raadio" :id "eestiraadio")
    (err-eri3
     :name "ERR Eri3" :id "eri3"))
  "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

;; ALL CHANNELS
;; https://eestiraadio.err.ee/api/v1/channels

(defconst radio-f--err-api-url
  "https://eestiraadio.err.ee/api/v1/channels/<<id>>"
  "Template to retrieve metadata for ERR stations.")

(defconst radio-f--err-www-url
  "https://eestiraadio.err.ee/<<id>>"
  "URL Template for ERR station home pages.")


;; == STREAM URL ========

(defconst radio-f--err-l1-stream ;; AAC, 192kbps
  "https://live.err.ee/live/<<id>>.m3u8"
  "Template for ERR Level One stream playback.")


;; == PROCESSOR =================================

(defun radio-f--err-processor (data station)
  "Process ERR JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (root (cdr (assoc "data" data)))
         (channels (cdr (assoc "channels" root)))
         (now (aref channels 0))
         (artist (plist-get station :name))
         (title (cdr (assoc "seriesName" now)))
         (start (cdr (assoc "startTime" now)))
         (end (cdr (assoc "endTime" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,(format
                     "https://img.err.ee/insecure/resize:fit:620:620/plain/image:///%s"
                     (cdr (assoc "photoUrlBase" now)))))))

(provide 'radio-f-err)

;;; radio-f-err.el ends here
