;;; radio-f-lrt.el --- LRT plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Wed 18 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Lithuania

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
;; LRT plugin for Radio F: 4 Stations. LRT has no regional stations.


;;; Code:
;;
;; == STATION PLIST =====

(defconst radio-f--lrt-carrier
  '(:native "Lietuvos nacionalinis radijas ir televizija"
    :carrier lrt
    :api radio-f--lrt-api-url
    :l1-stream radio-f--lrt-l1-stream
    :www radio-f--lrt-www-url
    :processor radio-f--lrt-processor
    :timer 30)
  "Carrier metadata for the LRT carrier.")

(defconst radio-f--lrt-stations
  '((llrt-radijas
     :name "LRT Radijas" :id "radijas")
    (lrt-klasika
     :name "LRT Klasika" :id "klasika")
    (lrt-opus
     :name "LRT Opus" :id "opus")
    (lrt-100
     :name "LRT 100" :id "100"))
  "Station-specific metadata for LRT.")


;; == API URLS ==========

(defconst radio-f--lrt-api-url
  "https://www.lrt.lt/rest-api/live/lrt-<<id>>"
  "Template to retrieve metadata for LRT Radio.")


;; == WEB URLS ==========

(defconst radio-f--lrt-www-url
  "https://www.lrt.lt/mediateka/tiesiogiai/lrt-<<id>>"
  "URL Template for LRT station home pages.")


;; == STREAM URLS =======

(defconst radio-f--lrt-l1-stream
  "https://stream-live.lrt.lt/radio_<<id>>/lrt_<<id>>.m3u8"
  "Template for LRT Level One audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--lrt-processor (data station)
  "Process LRT DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (now (cdr (assoc "currentProgram" data)))
         (artist (cdr (assoc "channelTitle" now)))
         (title (cdr (assoc "title" now)))
         (start (cdr (assoc "timeStart" now)))
         (end   (cdr (assoc "timeEnd" now)))
         (visual-url (cdr (assoc "imageUrl" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,visual-url))))


(provide 'radio-f-lrt)

;;; radio-f-lrt.el ends here
