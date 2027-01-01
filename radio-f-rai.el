;;; radio-f-rai.el --- Rai plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Wed 11 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Italy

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
;; Rai (Italy) plugin for Radio F: 15 Stations.
;;
;; I think Rai's classical stations either still use vinyl records or they've
;; converted their vinyl collection to digital, as I can hear from time
;; to time telltale 33 1/3 RPM scratches on some of the pieces they play.
;;
;; I oddly find that comforting.
;;
;; https://www.raiplaysound.it/palinsesto/onAir.json
;; https://www.raiplaysound.it/dirette.json
;; https://www.raiplaysound.it/generi/Audiolibri-bb15c098-6692-48f6-b7be-94afb06399ff.json

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rai-carrier
  '(:native "Radiotelevisione italiana"
    :carrier rai
    :api nil
    :l1-stream radio-f--rai-l1-stream
    :l2-stream radio-f--rai-l2-stream
    :www radio-f--rai-www-url
    :processor radio-f--rai-processor
    :visual "assets/rai/rai-logo.webp"
    :timer 30)
  "Metadata for the Rai carrier.")

(defconst radio-f--rai-stations
  '((rai-1
     :name "Rai Radio 1" :id "1"
     :web "radio1" :l1 "radiounoest" :key "2032586")
    (rai-1-sport
     :name "Rai Radio 1 Sport" :id "13"
     :web "radio1sport" :l1 "radiounosportest" :key "2032591")
    (rai-2
     :name "Rai Radio 2" :id "2"
     :web "radio2" :l1 "radiodue" :key "2032592")
    (rai-noname
     :name "No Name Radio" :id "15"
     :web "nonameradio" :l1 "radiodueindie" :key "2032593")
    (rai-3
     :name "Rai Radio 3" :id "3"
     :web "radio3" :l1 "radiotre" :key "2032594")
    (rai-3-classica
     :name "Rai Radio 3 Classica" :id "5"
     :web "radio3classica" :l1 "radiotreclassica" :key "2032595")
    (rai-tutta-italiana
     :name "Rai Tutta Italiana" :id "4"
     :web "radiotuttaitaliana" :l1 "radiotuttaitaliana" :key "2032596")
    (rai-gr-parliament
     :name "Rai Gr Parlamento" :id "7"
     :web "grparlamento" :l1 "radioparlamento" :key "2032597")
    (rai-techete
     :name "Rai Radio Techetè" :id "9"
     :web "radiotechete" :l1 "radiotechete" :key "2032598")
    (rai-napoli
     :name "Rai Radio Live Napoli" :id "10"
     :web "radiolivenapoli" :l1 "radiolive" :key "2032599")
    (rai-kids
     :name "Rai Radio Kids" :id "11"
     :web "radiokids" :l1 "radiokids" :key "2032600")
    (rai-iso
     :name "Rai Isoradio" :id "6"
     :web "isoradio" :l1 "isoradioest" :key "2032602")
    (rai-sudtirol
     :name "Rai Radio Südtirol" :id "6"
     :web "radiosuedtirol"
     :l1-stream radio-f--rai-sudtirol-stream-level-one
     :l2-stream nil)
    (rai-trst-a
     :name "Rai Radio Trst A" :id "friuliaudio1"
     :web "radiotrsta" :hash "8e7439fdb1694c8da3a0fd63e4dda518"
     :l1-stream radio-f--rai-regional-stream-level-one
     :l2-stream nil)
    (rai-san-morino
     :name "Rai San Morino" :id "radiosanmarino1"
     :web "radio1" :hash "8e7439fdb1694c8da3a0fd63e4dda518"
     :l1-stream radio-f--rai-regional-stream-level-one
     :l2-stream nil))
    "Input data used by the URL templates to retrieve metadata, stream types,
and web links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--rai-api-url
  "https://www.raiplaysound.it/palinsesto/onAir.json"
  "Template to retrieve metadata from all supported carriers through
the ARD Audiothek API.")

(defconst radio-f--rai-www-url
  "https://www.raiplaysound.it/<<web>>"
  "URL Template for RAI Station Web presence.")


;; == STREAM URLS =======

(defconst radio-f--rai-l1-stream ;; AAC, 192kbps
  "https://<<l1>>-live.akamaized.net/hls/live/<<key>>/<<l1>>/<<l1>>/playlist.m3u8"
  "Template used to return a RAI Level One audio stream for playback.")

(defconst radio-f--rai-l2-stream ;; MP3, 128kbps
  "https://icestreaming.rai.it/<<id>>.mp3"
  "Template used to return a RAI Level Two audio stream for playback.")

(defconst radio-f--rai-sudtirol-stream-level-one ;; MP3, 128kbps
  "https://radiobzlive.rai.it/RAI_Suedtirol"
  "Template used to return a Rai Radio Südtirol Level One stream
for playback.")

(defconst radio-f--rai-regional-stream-level-one ;; MP3, 128kbps
  "https://<<hash>>.msvdn.net/<<id>>/hls/playlist_mo.m3u8"
  "Template used to return a regional Rai Level One stream for playback.")


;; == PROCESSORS ================================

(defun radio-f--rai-processor (data station)
  "Process RAI JSON DATA provided by ARD Audiothek for STATION."
  (let* ((name (plist-get station :name))
         ;; (data (cdr (assoc "on_air" data)))
         ;; (now (aref data 0))
         ;; (artist (plist-get station :name))
         ;; (title (cdr (assoc "subTitle" credits)))
         ;; (start
         ;;  (time-convert
         ;;   (date-to-time
         ;;    (cdr (assoc "startDate" now)))
         ;;   'integer))
         ;; (end
         ;;  (time-convert
         ;;   (date-to-time
         ;;    (cdr (assoc "endDate" now)))
         ;;   'integer))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name visual-id))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,name)
      ;; (title      . ,title)
      ;; (start      . ,start)
      ;; (end        . ,end)
      (visual-id . ,visual-id))))


(provide 'radio-f-rai)

;; radio-f-rai.el ends here
