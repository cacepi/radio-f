;;; radio-f-pbs.el --- PBS plugin for Radio F -*- lexical-binding: t; -*-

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
;; PBS (Malta) plugin for Radio F: 3 Stations.
;;


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--pbs-carrier
  '(:native "Radju Malta"
    :carrier pbs
    :api nil
    :www radio-f--pbs-www-url
    :processor radio-f--pbs-processor
    :timer 30)
  "Metadata for the PBS carrier.")

(defconst radio-f--pbs-stations
  '((pbs-magic
     :name "Malta Magic" :id "6076" :server "s46"
     :www radio-f--malta-magic-www-url
     :l1-stream radio-f--pbs-malta-magic-l1-stream
     :visual "assets/pbs/malta-magic.webp")
    (pbs-radju
     :name "Radju Malta" :id "6982" :server "s38" :web "6"
     :l1-stream radio-f--pbs-radju-malta-l1-stream
     :visual "assets/pbs/radju-malta-1.webp")
    (pbs-radju-2
     :name "Radju Malta 2" :id "4954" :server "s11" :web "7"
     :l1-stream radio-f--radju-malta-two-l1-stream
     :visual "assets/pbs/radju-malta-2.webp"))
  "Station-specific metadata for PBS.")


;; == API URLS ==========

(defconst radio-f--pbs-www-url
  "https://tvmi.mt/live/<<web>>"
  "Template to retrieve a URL for an PBS station.")

(defconst radio-f--malta-magic-www-url
  "https://magic.mt"
  "URL for PB Malta Magic.")

;; == STREAM URL ========

(defconst radio-f--pbs-radju-malta-l1-stream
  "https://s38.myradiostream.com/6982/listen.mp3"
  "Template for Radju Malta Level One audio stream playback.")

(defconst radio-f--radju-malta-two-l1-stream
  "https://s11.myradiostream.com/4954/listen.mp3"
  "Template for Radju Malta 2 Level One audio stream playback.")

(defconst radio-f--pbs-malta-magic-l1-stream
  "https://s46.myradiostream.com/6076/listen.mp3"
  "Template for PBS Malta Magic Level One audio stream playback.")


;; == PROCESSORS ================================

;; PBS has no usable JSON feed.

(defun radio-f--pbs-processor (data station)
  "Process PBS JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (artist (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s|%s" name artist visual-id))))
    `((name       . ,name)
      (artist     . ,artist)
      (visual-id  . ,visual-id)
      (item-id    . ,item-id)
      (timer      . ,timer))))

(provide 'radio-f-pbs)

;;; radio-f-pbs.el ends here
