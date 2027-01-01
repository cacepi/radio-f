;; radio-f-bbc.el --- BBC plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Thu 20 Aug 26
;; Keywords: hypermedia, network, streaming, radio, BBC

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
;; BBC Plugin for Radio F.
;; 71 stations.  God Save The King.


;;; Code:


;; More commentary:
;; Look at this plist.  The *only* value the BBC needs to find every single
;; thing across several JSON endpoints, audio streams, and its web pages for
;; individual stations is that one :id key.  Need the web site for a station?
;; Put :id here.  Need the low bitrate stream?  Put :id there.  No need for
;; multiple processors or backup artwork, because the schema for every station
;; is exactly the same, and the BBC *always* provides artwork for a station.
;; Even the stations in the Shetlands, Orkney, or the Channel islands have
;; artwork.  That's how you build an API.  Very simple, very... actually,
;; I don't know if The Beeb does "demure."


;; == STATION PLIST =====

(defconst radio-f--bbc-carrier
  '(:native "British Broadcasting Corporation"
    :carrier bbc
    :api radio-f--bbc-api-url
    :l1-stream radio-f--bbc-l1-stream
    :l2-stream radio-f--bbc-l2-stream
    :www radio-f--bbc-www-url
    :processor radio-f--bbc-processor
    :timer 60)
  "Carrier metadata for the BBC.")

(defconst radio-f--bbc-stations
  '((radio-1
     :name "BBC Radio 1" :id "bbc_radio_one")
    (radio-1-anthems
     :name "BBC Radio 1 Anthems" :id "bbc_radio_one_anthems")
    (radio-1-dance
     :name "BBC Radio 1 Dance" :id "bbc_radio_one_dance")
    (radio-1-extra
     :name "BBC Radio 1 Extra" :id "bbc_1xtra")
    (radio-2
     :name "BBC Radio 2" :id "bbc_radio_two")
    (radio-3
     :name "BBC Radio 3" :id "bbc_radio_three")
    (radio-3-unwind
     :name "BBC Radio 3 Unwind" :id "bbc_radio_three_unwind")
    (radio-4-fm
     :name "BBC Radio 4 FM" :id "bbc_radio_fourfm")
    (radio-4-extra
     :name "BBC Radio 4 Extra" :id "bbc_radio_four_extra")
    (radio-5-live
     :name "BBC Radio 5 Live" :id "bbc_radio_five_live")
    (radio-6-music
     :name "BBC Radio 6 Music" :id "bbc_6music")
    (asian-network
     :name "BBC Asian Network" :id "bbc_asian_network")
    (world-service
     :name "BBC World Service" :id "bbc_world_service")
    (radio-scotland
     :name "BBC Radio Scotland" :id "bbc_radio_scotland_fm")
    (radio-scotland-extra
     :name "BBC Radio Scotland Extra" :id "bbc_radio_scotland_mw")
    (orkney
     :name "BBC Orkney" :id "bbc_radio_orkney")
    (shetland
     :name "BBC Shetland" :id "bbc_radio_shetland")
    (foyle
     :name "BBC Foyle" :id "bbc_radio_foyle")
    (ulster
     :name "BBC Ulster" :id "bbc_radio_ulster")
    (nan-gaidheal
     :name "BBC Radio nan Gàidheal" :id "bbc_radio_nan_gaidheal")
    ;; UK exclusive stations.
    (sports-extra
     :name "BBC Radio Five Live Sports Extra"
     :id "bbc_radio_five_live_sports_extra")
    (sports-extra-2
     :name "BBC Radio Five Sports Extra 2"
     :id "bbc_radio_five_sports_extra_2")
    (sports-extra-3
     :name "BBC Radio Five Sports Extra 3"
     :id "bbc_radio_five_sports_extra_3")
    (cbeebies-radio
     :name "CBeebies Radio" :id "cbeebies_radio")
    (six-indie-forever
     :name "BBC Radio Six Indie Forever" :id "bbc_six_indie_forever")
    (sounds-news
     :name "BBC Sounds News" :id "bbc_sounds_news")
    ;; The BBC doesn't want the world to learn Welsh.
    (wales-extra
     :name "BBC Radio Wales Extra" :id "bbc_radio_wales_am")
    (radio-wales
     :name "BBC Radio Wales" :id "bbc_radio_wales_fm")
    (cymru
     :name "BBC Cymru" :id "bbc_radio_cymru")
    (cymru-2
     :name "BBC Cymru 2" :id "bbc_radio_cymru_2")
    ;; Local stations
    (berkshire
     :name "BBC Berkshire" :id "bbc_radio_berkshire")
    (bristol
     :name "BBC Bristol" :id "bbc_radio_bristol")
    (cambridge
     :name "BBC Cambridge" :id "bbc_radio_cambridge")
    (cornwall
     :name "BBC Cornwall" :id "bbc_radio_cornwall")
    (coventry
     :name "BBC Coventry Warwickshire"
     :id "bbc_radio_coventry_warwickshire")
    (cumbria
     :name "BBC Cumbria" :id "bbc_radio_cumbria")
    (derby
     :name "BBC Derby" :id "bbc_radio_derby")
    (devon
     :name "BBC Devon" :id "bbc_radio_devon")
    (essex
     :name "BBC Essex" :id "bbc_radio_essex")
    (gloucester
     :name "BBC Gloucestershire" :id "bbc_radio_gloucestershire")
    (guernsey
     :name "BBC Guernsey" :id "bbc_radio_guernsey")
    (hereford
     :name "BBC Hereford Worcester" :id "bbc_radio_hereford_worcester")
    (humberside
     :name "BBC Humberside" :id "bbc_radio_humberside")
    (jersey
     :name "BBC Jersey" :id "bbc_radio_jersey")
    (kent
     :name "BBC Kent" :id "bbc_radio_kent")
    (lancashire
     :name "BBC Lancashire" :id "bbc_radio_lancashire")
    (leeds
     :name "BBC Leeds" :id "bbc_radio_leeds")
    (leicester
     :name "BBC Leicster" :id "bbc_radio_leicester")
    (lincolnshire
     :name "BBC Lincolnshire" :id "bbc_radio_lincolnshire")
    (london
     :name "BBC London" :id "bbc_london")
    (manchester
     :name "BBC Manchester" :id "bbc_radio_manchester")
    (merseyside
     :name "BBC Merseyside" :id "bbc_radio_merseyside")
    (newcastle
     :name "BBC Newcastle" :id "bbc_radio_newcastle")
    (norfolk
     :name "BBC Norfolk" :id "bbc_radio_norfolk")
    (northampton
     :name "BBC Northampton" :id "bbc_radio_northampton")
    (nottingham
     :name "BBC Nottingham" :id "bbc_radio_nottingham")
    (oxford
     :name "BBC Oxford" :id "bbc_radio_oxford")
    (sheffield
     :name "BBC Sheffield" :id "bbc_radio_sheffield")
    (shropshire
     :name "BBC Shropshire" :id "bbc_radio_shropshire")
    (solent
     :name "BBC Solent" :id "bbc_radio_solent")
    (solent-west-dorset
     :name "BBC Solent West Dorset" :id "bbc_radio_solent_west_dorset")
    (somerset-sound
     :name "BBC Somerset Sound" :id "bbc_radio_somerset_sound")
    (stoke
     :name "BBC Stoke" :id "bbc_radio_stoke")
    (suffolk
     :name "BBC Suffolk" :id "bbc_radio_suffolk")
    (surrey
     :name "BBC Surrey" :id "bbc_radio_surrey")
    (sussex
     :name "BBC Sussex" :id "bbc_radio_sussex")
    (tees
     :name "BBC Tees" :id "bbc_tees")
    (three-counties
     :name "BBC Three Counties Radio" :id "bbc_three_counties_radio")
    (wiltshire
     :name "BBC Wiltshire" :id "bbc_radio_wiltshire")
    (bbc-wm
     :name "BBC WM" :id "bbc_wm")
    (york
     :name "BBC York" :id "bbc_radio_york"))
    "Station-specific metadata for the BBC.")


;; == API URLS ==========

(defconst radio-f--bbc-api-url
  "https://rms.api.bbc.co.uk/v2/broadcasts/poll/<<id>>"
  "Recipe used to retrieve JSON program data from the BBC.")

;; This API doesn't return the currently playing song, but is used
;; for a program's playlist, and is not refreshed until well after
;; the song has started, sometimes late by up to 90 seconds. It no
;; worky for the views.
;;
;; It's somewhat comforting to know that even the Beeb isn't perfect.
;; This template is unused.

;; (defconst radio-f--bbc-track-api-url
;;   "https://rms.api.bbc.co.uk/v2/services/<<id>>/segments/latest?limit=5"
;;     "Recipe used to retrieve JSON track data from the BBC.")


;; == WEB URL ==========

(defconst radio-f--bbc-www-url
  "https://www.bbc.co.uk/sounds/play/live/<<id>>/"
  "URL template for BBC station home pages.")


;; == STREAM URLS =======

(defconst radio-f--bbc-l1-stream
  "https://lsn.lv/bbcradio.m3u8?station=<<id>>&bitrate=320000"
  "Template for BBC Level One stream playback.")

(defconst radio-f--bbc-l2-stream
  "https://lsn.lv/bbcradio.m3u8?station=<<id>>&bitrate=96000"
  "Template for BBC Level Two stream playback.")


;; == PROCESSORS ================================

(defun radio-f--bbc-processor (data station)
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (data (cdr (assoc "data" data)))
         (now (aref data 0))
         (titles (cdr (assoc "titles" now)))
         (image-url (cdr (assoc "image_url" now)))
         (item-id (cdr (assoc "id" now)))
         (artist (cdr (assoc "primary" titles)))
         (title (cdr (assoc "secondary" titles)))
         (start (time-convert
                 (date-to-time
                  (cdr (assoc "start" now)))
                 'integer))
         (end (time-convert
               (date-to-time
                (cdr (assoc "end" now)))
               'integer)))
    `((name    . ,name)
      (item-id . ,item-id)
      (artist  . ,artist)
      (title   . ,title)
      (start   . ,start)
      (end     . ,end)
      (timer   . ,timer)
      (visual-url
       . ,(and image-url
               (replace-regexp-in-string
                "{recipe}" "400x400" image-url t t))))))

(provide 'radio-f-bbc)

;;; radio-f-bbc.el ends here
