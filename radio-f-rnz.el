;;; radio-f-rnz.el --- RNZ plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Fri 13 Nov 26
;; Keywords: hypermedia, network, streaming, radio, New Zealand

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
;; RNZ (New Zealand) plugin for Radio F: 3 stations.
;;

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rnz-carrier
  '(:native "Radio New Zealand"
    :carrier rnz
    :api nil
    :www radio-f--rnz-www-url
    :l1-stream radio-f--rnz-l1-stream
    :processor radio-f--rnz-processor
    :timer nil)
  "Metadata for the RNZ carrier.")

(defconst radio-f--rnz-stations
  '((rnz-national
     :name "RNZ National":id "national"
     :web "national" :visual "assets/rnz/rnz.png")
    (rnz-concert
     :name "RNZ Concert" :id "concert"
     :web "concert" :visual "assets/rnz/rnz.png")
    (rnz-pacific
     :name "RNZ Pacific" :id "pacific"
     :web "international" :visual "assets/rnz/rnz.png"))
    "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--rnz-www-url
  "https://www.rnz.co.nz/<<web>>"
  "URL template for RNZ station home pages.")


;; == STREAM URLS =======

(defconst radio-f--rnz-l1-stream ;; AAC, 192kbps
  "https://rnz.streamguys1.com/<<id>>/<<id>>/playlist.m3u8"
  "Template for ABC Level One audio stream playback.")


;; == PROCESSORS ================================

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

;; radio-f-rnz.el ends here
