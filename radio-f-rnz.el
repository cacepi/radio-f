;;; radio-f-rnz.el --- RNZ plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Fri 13 Nov 26
;; Keywords: hypermedia, network, streaming, radio, New Zealand

;; This file is NOT part of Emacs.

;; Copyright (C) 2026 Jason Martens.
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
;; RNZ (New Zealand) plugin for Radio F: 3 stations ATM.
;;

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rnz-stations
  '((rnz-national
     :name "RNZ National" :carrier rnz :id "national"
     :www "national" :api radio-f--rnz-api-url
     :l1-stream radio-f--rnz-stream-level-one
     :processor radio-f--rnz-processor
     :visual "assets/rnz/rnz.png")
    (rnz-concert
     :name "RNZ Concert" :carrier rnz :id "concert"
     :www "concert" :api radio-f--rnz-api-url
     :l1-stream radio-f--rnz-stream-level-one
     :processor radio-f--rnz-processor
     :visual "assets/rnz/rnz.png")
    (rnz-pacific
     :name "RNZ Pacific" :carrier rnz :id "pacific"
     :www "international" :api radio-f--rnz-api-url
     :l1-stream radio-f--rnz-stream-level-one
     :processor radio-f--rnz-processor
     :visual "assets/rnz/rnz.png"))
    "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--rnz-api-url
  "https://api.ardaudiothek.de/organizations"
  "Recipe used to retrieve JSON program data from RNZ.")

(defconst radio-f--rnz-www-url
  "https://www.rnz.co.nz/<<www>>"
  "URL template for RNZ station home pages.")


;; == STREAM URLS =======

(defconst radio-f--rnz-stream-level-one ;; AAC, 192kbps
  "https://rnz.streamguys1.com/<<id>>/<<id>>/playlist.m3u8"
  "Template for ABC Level One audio stream playback.")


;; == STREAM LEVELS =====

(defconst radio-f--rnz-streams
  `((One     . ,radio-f--rnz-stream-level-one)
    (default . ,radio-f--rnz-stream-level-one))
  "Audio stream templates provided by the ABC.")


;; == PROCESSORS ================================

;; No JSON feed for RNZ.
(defun radio-f--rnz-processor (data station)
  "Process RNZ JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name visual-id))))
    `((name       . ,name)
      (artist     . ,name)
      (visual-id  . ,visual-id)
      (item-id    . ,item-id))))


(provide 'radio-f-rnz)
