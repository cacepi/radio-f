;;; radio-f-pbs.el --- PBS plugin for Radio F -*- lexical-binding: t; -*-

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
;; PBS (Malta) plugin for Radio F: 3 Stations.
;;


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--pbs-stations
  '((pbs-magic
     :name "Malta Magic" :carrier pbs :id "6076" :server "s46"
     :api radio-f--pbs-api-url :l1-stream radio-f--pbs-malta-magic-stream-level-one
     :processor radio-f--pbs-processor :visual "assets/pbs/malta-magic.jpg")
    (pbs-radju
     :name "Radju Malta" :carrier pbs :id "6982" :server "s38"
     :api radio-f--pbs-api-url :l1-stream radio-f--pbs-radju-malta-stream-level-one
     :processor radio-f--pbs-processor :visual "assets/pbs/radju-malta-1.jpg")
    (pbs-radju-2
     :name "Radju Malta 2" :carrier pbs :id "4954" :server "s11"
     :api radio-f--pbs-api-url :l1-stream radio-f--radju-malta-two-stream-level-one
     :processor radio-f--pbs-processor :visual "assets/pbs/radju-malta-2.jpg"))
  "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--pbs-api-url
  "https://<<server>>.myradiostream.com/<<id>>/stats?sid=1&json=1"
  "Template to retrieve metadata for PBS stations.")

(defconst radio-f--pbs-url
  "https://pbs.mt/live/5"
  "Template to retrieve a URL for an PBS station.")


;; == STREAM URL ========

(defconst radio-f--pbs-radju-malta-stream-level-one
  "https://s38.myradiostream.com/6982/listen.mp3"
  "Template for Radju Malta Level One audio stream playback.")

(defconst radio-f--radju-malta-two-stream-level-one
  "https://s11.myradiostream.com/4954/listen.mp3"
  "Template for Radju Malta 2 Level One audio stream playback.")

(defconst radio-f--pbs-malta-magic-stream-level-one
  "https://s46.myradiostream.com/6076/listen.mp3"
  "Template for PBS Malta Magic Level One audio stream playback.")


;; HELPERS

(defun radio-f--set-pbs-stream-level-one ()
  (let* ((station (radio-f--get-current-station-data))
         (l1-stream (plist-get station :l1-stream)))
    (setq radio-f--pbs-stream-level-one
          (symbol-value l1-stream))))


;; == STREAM LEVELS =====

(defvar radio-f--pbs-streams
  `((One     . radio-f--set-pbs-stream-level-one)
    (_       . radio-f--set-pbs-stream-level-one))
  "Audio stream templates provided by PBS.")


;; == PROCESSORS ================================

;; PBS has no usable JSON feed.

(defun radio-f--pbs-processor (data station)
  "Process PBS JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (artist (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s|%s" name artist visual-id))))
    `((name       . ,name)
      (artist     . ,artist)
      (visual-id  . ,visual-id)
      (item-id    . ,item-id))))

(provide 'radio-f-pbs)

;;; radio-f-pbs.el ends here
