;;; radio-f-tvmi.el --- TVMI plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Tue 10 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Estonia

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
;; TVMI (Malta) plugin for Radio F: 3 Stations.
;;

;;; Code:

;; API
;; HLS

;; HLS
;; https://s46.myradiostream.com/6076/listen.mp3
;; API
;; https://s46.myradiostream.com/6076/stats?sid=1&json=1

;; STREAM
;; https://s38.myradiostream.com/6982/listen.mp3
;; https://s38.myradiostream.com/6982/stats?sid=1&json=1

;; https://s11.myradiostream.com/4954/listen.mp3
;; https://s11.myradiostream.com/4954/stats?sid=1&json=1

;; == STATION PLIST =====

(defconst radio-f--tvmi-stations
  '((tvmi-magic
     :name "TVMI Magic" :carrier tvmi :id "6076" :server "s46"
     :api radio-f--tvmi-api-url :l1-stream radio-f--tvmi-ras1-stream-level-one
     :processor radio-f--tvmi-processor :visual "assets/tvmi/tvmi.png")
    (tvmi-radju
     :name "TVMI Radju Malta" :carrier tvmi :id "6982" :server "s38"
     :api nil :l1-stream radio-f--tvmi-ras2-stream-level-one
     :processor radio-f--tvmi-processor :visual "assets/tvmi/tvmi.jpg")
    (tvmi-radju-2
     :name "TVMI Radju Malta 2" :carrier tvmi :id "4954" :server "s11"
     :api nil :l1-stream radio-f--tvmi-ras-rondo-stream-level-one
     :processor radio-f--tvmi-processor :visual "assets/tvmi/tvmi.png"))
  "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--tvmi-api-url
  "https://<<server>>.myradiostream.com/<<id>>/stats?sid=1&json=1"
  "Template to retrieve metadata for TVMI stations.")

(defconst radio-f--tvmi-url
  "https://tvmi.mt/live/5"
  "Template to retrieve a URL for an TVMI station.")


;; == STREAM URL ========

(defconst radio-f--tvmi-ras1-stream-level-one
  "https://tvmi-radio-live.akamaized.net/streymi/ras1/ras1.m3u8"
  "Template used to return a Level One audio stream for playback.")

(defconst radio-f--tvmi-ras2-stream-level-one
  "https://tvmi-radio-live.akamaized.net/streymi/ras2/ras2.m3u8"
  "Template used to return a Level One audio stream for playback.")

(defconst radio-f--tvmi-ras-rondo-stream-level-one
  "https://tvmi-radio-live.akamaized.net/streymi/rondo/rondo/rondo.m3u8"
  "Template used to return a Level One audio stream for playback.")


;; HELPERS

(defun radio-f--set-tvmi-stream-level-one ()
  (let* ((station (radio-f--get-current-station-data))
         (l1-stream (plist-get station :l1-stream)))
    (setq radio-f--tvmi-stream-level-one
          (symbol-value l1-stream))))


;; == STREAM LEVELS =====

(defvar radio-f--tvmi-streams
  `((One     . radio-f--set-tvmi-stream-level-one)
    (_       . radio-f--set-tvmi-stream-level-one))
  "Audio stream templates provided by TVMI.")


;; == PROCESSORS ================================

;; TVMI has no usable JSON feed.

(defun radio-f--tvmi-processor (data station)
  "Process TVMI JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (artist (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist visual-id))))
    `((name       . ,name)
      (artist     . ,artist)
      (visual-id  . ,visual-id)
      (item-id    . ,item-id))))

(provide 'radio-f-tvmi)

;;; radio-f-tvmi.el ends here
