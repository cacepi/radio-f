;; radio-f-rte.el --- RTÈ plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sat 22 Aug 26
;; Keywords: hypermedia, network, streaming, radio, RTÉ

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

;; RTÈ plugin for Radio F.  5 stations.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rte-carrier
  '(:native "Raidió Teilifís Éireann"
    :carrier rte
    :api radio-f--rte-api-url
    :www radio-f--rte-www-url
    :l1-stream radio-f--rte-l1-stream
    :l2-stream radio-f--rte-l2-stream
    :processor radio-f--rte-processor
    :timer 30)
  "Metadata for the RTÈ carrier.")

(defconst radio-f--rte-stations
  '((radio1
     :name "RTÉ Radio 1" :id "radio1" :tag "rteradio1"
     :channel "9" :web "radio1" :metadata rte)
    (2fm
     :name "RTÉ 2FM" :id "2fm" :tag "rte2fm"
     :channel "1" :web "2fm" :metadata rte)
    (rnag
     :name "RTÉ Raidió na Gaeltachta" :id "rnag" :tag "rteraidionagaeltachta"
     :channel "17" :web "rnag" :metadata rte)
    (lyricfm
     :name "RTÉ Lyric FM" :id "lyric" :tag "rtelyricfm"
     :channel "16" :web "lyricfm" :metadata rte)
    (gold
     :name "RTÉ Gold" :id "gold" :tag "rtegold"
     :channel "22" :web "gold" :metadata rte))
  "Station-specific metadata for RTÈ.")


;; == API URLS ==========

(defconst radio-f--rte-api-url
  "https://www.rte.ie/feeds/livelistings/playlist/?source=rte.ie&platform=iphone&channelid=<<channel>>"
  "Template used to retrieve live listings JSON from RTÉ.")

(defconst ratio-f--rte-schedule-url
  "https://www.rte.ie/radio/<<id>>/schedule/<<yyyymmdd>>/"
  "Template used to retrieve daily schedule JSON data from RTÉ.")


;; == WEB URL ===========

(defconst radio-f--rte-www-url
  "https://www.rte.ie/radio/<<www>>/"
  "Template used to return a station's URL on the RTÉ web site.")


;; == STREAM URLS =======

(defconst radio-f--rte-l1-stream
  "https://www.rte.ie/manifests/<<id>>.m3u8"
  "Template used to return a level one stream for playback.")

(defconst radio-f--rte-l2-stream
  "https://icecast1.rte.ie/<<id>>"
  "Template used to return a level two stream for playback.")


;; == PROCESSOR =================================

(defun radio-f--rte-processor (data station)
  (let* ((name (plist-get station :name))
         (now (aref data 0)))
    `((name       . ,name)
      (artist     . ,(cdr (assoc "channel" now)))
      (title      . ,(cdr (assoc "progName" now)))
      (start      . ,(floor (float-time
                      (date-to-time (cdr (assoc "progDate" now))))))
      (end        . ,(cdr (assoc "endDate_ts" now)))
      (item-id
       (secure-hash
        'sha3-224
        (format "%s|%s|%s|%s" artist title start end)))
      (visual-url . ,(cdr (assoc "thumbnail" now))))))

(provide 'radio-f-rte)

;; radio-f-rte.el ends here
