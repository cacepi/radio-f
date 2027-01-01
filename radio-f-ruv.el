;;; radio-f-ruv.el --- RUV plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Tue 10 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Iceland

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
;; RUV (Iceland) plugin for Radio F: 3 Stations.
;;

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--ruv-carrier
  '(:native "Ríkisútvarpið"
    :carrier ruv
    :api nil
    :www radio-f--ruv-www-url
    :processor radio-f--ruv-processor
    :timer nil)
  "Carrier metadata for RUV.")

(defconst radio-f--ruv-stations
  '((ruv-ras1
     :name "RUV RÁS 1" :id "ras1"
     :l1-stream radio-f--ruv-ras1-l1-stream
     :visual "assets/ruv/ruv-ras1.webp")
    (ruv-ras2
     :name "RUV RÁS 2" :id "ras2"
     :l1-stream radio-f--ruv-ras2-l1-stream
     :visual "assets/ruv/ruv-ras2.webp")
    (ruv-rondo
     :name "RUV RÁS RONDÓ" :id "rondo"
     :l1-stream radio-f--ruv-ras-rondo-l1-stream
     :visual "assets/ruv/ruv-rondo.webp"))
  "Station specific metadata for the RUV carrier.")


;; == API URLS ==========

(defconst radio-f--ruv-www-url
  "https://www.ruv.is/<<id>>"
  "URL Template for RUV station home pages.")


;; == STREAM URL ========

(defconst radio-f--ruv-ras1-l1-stream
  "https://ruv-radio-live.akamaized.net/streymi/ras1/ras1.m3u8"
  "URL for RUV Rás 1 Level One stream playback.")

(defconst radio-f--ruv-ras2-l1-stream
  "https://ruv-radio-live.akamaized.net/streymi/ras2/ras2.m3u8"
  "URL for RUV Rás 2 Level One stream playback.")

(defconst radio-f--ruv-ras-rondo-l1-stream
  "https://ruv-radio-live.akamaized.net/streymi/rondo/rondo/rondo.m3u8"
  "URL for RUV Rondó Level One stream playback.")


;; == PROCESSORS ================================

(defun radio-f--ruv-processor (data station)
  "Process RUV DATA for STATION."
  (let* ((name (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name visual-id))))
    `((name       . ,name)
      (artist     . ,name)
      (visual-id  . ,visual-id)
      (item-id    . ,item-id))))

(provide 'radio-f-ruv)

;; radio-f-ruv.el ends here
