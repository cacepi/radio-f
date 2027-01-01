;; radio-f-sbfm.el --- Shonan Beach FM plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Mon 24 Aug 26
;; Keywords: hypermedia, network, streaming, radio, Japan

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
;; Shonan Beach FM is a small, community owned Japanese station
;; in Kanagawa Prefecture.  Jazz format (thumbs up) with a
;; text-to-speech news reader.  As a small station, it has a
;; seat-of-the-pants feel to it that I just love.  I imagine
;; pirate radio from a ship in the North Sea during the '60s
;; sounding like this.  Single mp3 stream.


;;; Code:

(defconst radio-f--sbfm-carrier
  '(:native "Shonan Beach FM"
    :carrier sbfm
    :api radio-f--sbfm-api-url
    :l1-stream radio-f--sbfm-l1-stream
    :www radio-f-sbfm-www-url
    :processor radio-f--sbfm-processor
    :timer 30)
  "Metadata for the SBFM carrier.")

(defconst radio-f--sbfm-stations
  '((sbfm
     :name "Shonan Beach FM 78.9"))
  "Station-specific metadata for SBFM.")

(defconst radio-f--sbfm-api-url
  "https://www.beachfm.co.jp/wp-content/uploads/now_play.json"
  "Template used to retrieve live listings JSON from Shonan Beach FM.")

(defconst radio-f--sbfm-www-url
  "https://www.beachfm.co.jp/"
  "Template used to return a station's URL on the Shonan Beach FM web site.")

(defconst radio-f--sbfm-l1-stream
  "https://shonanbeachfm.out.airtime.pro:8000/shonanbeachfm_a"
    "Template used to a level one stream for playback.")

(defun radio-f--sbfm-processor (data station)
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (now data))
    `((name       . ,name)
      (artist     . ,(cdr (assoc "aartist" now)))
      (title      . ,(cdr (assoc "title" now)))
      (start      . ,(floor (float-time
                             (date-to-time (cdr (assoc "datetime" now))))))
      (end        . ,(floor (float-time
                             (date-to-time (cdr (assoc "datetime" now))))))
      (timer      . ,timer)
      (item-id
       (secure-hash
        'sha3-224
        (format "%s|%s|%s|%s" artist title start end)))
      (visual-url . ,(cdr (assoc "imagepath" now))))))

(provide 'radio-f-sbfm)

;;; radio-f-sbfm.el ends here
