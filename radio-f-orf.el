;;; radio-f-orf.el --- ORF plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Mon 9 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Austria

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
;; ORF plugin for Radio F: 14 Stations.
;; Artwork retrieval currently broken.

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--orf-carrier
  '(:native "Österreichischer Rundfunk"
    :carrier orf
    :api radio-f--orf-api-url
    :l1-stream radio-f--orf-l1-stream
    :www radio-f--orf-www-url
    :processor radio-f--orf-processor
    :timer 30)
  "Metadata for the ORF carrier.")

(defconst radio-f--orf-stations
  '((hitradio-O3
     :name "ORF Hitradio Ö3" :carrier orf :id "oe3"
     :visual "assets/orf/hitradio-0e3.png")
    (orf-radio-01
     :name "ORF Radio Ö1" :carrier orf :id "oe1"
     :visual "assets/orf/orf-oe1.png")
    (orf-fm4
     :name "ORF FM4" :carrier orf :id "fm4"
     :visual "assets/orf/fm4-logo.png")
    (orf-salzburg
     :name "ORF Radio Salzburg" :carrier orf :id "sbg"
     :visual "assets/orf/orf-salzburg.webp")
    (orf-steiermark
     :name "ORF Radio Steiermark" :carrier orf :id "stm"
     :visual "assets/orf/orf-steiermark.webp")
    (orf-voralberg
     :name "ORF Radio Vorarlberg" :carrier orf :id "vbg"
     :visual "assets/orf/orf-voralberg.webp")
    (orf-oberosterreich
     :name "ORF Radio Oberösterreich" :carrier orf :id "ooe"
     :visual "assets/orf/orf-oberosterreich.webp")
    (orf-wien
     :name "ORF Radio Wien" :carrier orf :id "wie"
     :visual "assets/orf/orf-wien.webp")
    (orf-niederosterreich
     :name "ORF Radio Niederösterreich" :carrier orf :id "noe"
     :visual "assets/orf/orf-noe.webp")
    (orf-tirol
     :name "ORF Radio Tirol" :carrier orf :id "tir"
     :visual "assets/orf/orf-tirol.webp")
    (orf-karnten
     :name "ORF Radio Kärnten" :carrier orf :id "ktn"
     :visual "assets/orf/orf-karnten.webp")
    (orf-burgenland
     :name "ORF Radio Burgenland" :carrier orf :id "bgl"
     :visual "assets/orf/orf-burgenland.webp")
    (orf-slovenski
     :name "ORF Radio Slovenski Spored" :carrier orf :id "slo"
     :visual "assets/orf/orf-oe1.webp")
    (orf-oo1-campus
     :name "ORF Radio Ö1 Campus" :carrier orf :id "campus"
     :visual "assets/orf/orf-oe1.webp"))
  "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--orf-api-url
  "https://audioapi.orf.at/<<id>>/api/json/5.0/broadcast/onair"
  "Template to retrieve metadata for ORF Radio.")


;; == WEB URLS ==========

(defconst radio-f--orf-www-url
  "https://sound.orf.at/radio/<<id>>"
  "URL Template for ORF station home pages.")


;; == STREAM URLS =======

(defconst radio-f--orf-l1-stream
  "https://orf-live.ors-shoutcast.at/<<id>>-q2a"
  "Template for ORF Level One audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--orf-processor (data station)
  "Process ORF JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (payload (cdr (assoc "payload" data)))
         (now (cdr (assoc "item" payload)))
         (images (cdr (assoc "images" now)))
         ;; (0 (aref images 0))
         ;; (versions (cdr (assoc "versions" 0)))
         ;; (1 (aref versions 1))
         (artist (cdr (assoc "interpreter" now)))
         (title (cdr (assoc "title" now)))
         (start (time-convert
                 (date-to-time
                  (cdr (assoc "start" now)))
                 'integer))
         (end (time-convert
               (date-to-time
                (cdr (assoc "end" now)))
               'integer))
         ;; (image-url (cdr (assoc "path" 1)))
         (item-id (cdr (assoc "id" now))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer))))
      ;; (visual-url . ,image-url))))


(provide 'radio-f-orf)

;;; radio-f-orf.el ends here
