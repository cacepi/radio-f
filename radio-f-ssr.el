;; radio-f-ssr.el --- SSR plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Fri 13 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Switzerland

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
;; SRG SSR (Switzerland) Plugin for Radio F. 14 stations.
;;
;; The Swiss Broadcasting Corporation
;; (German: Schweizerische Radio- und Fernsehgesellschaft;
;; French: Société suisse de radiodiffusion et télévision;
;; Italian: Società svizzera di radiotelevisione;
;; Rumantsch: Societad Svizra da Radio e Televisiun)
;; is the Swiss public broadcasting association, thank you Wikipedia:
;;
;; https://en.wikipedia.org/wiki/Swiss_Broadcasting_Corporation
;;
;; What this means for Radio F is that SSR carrier is really four carriers
;; in one:
;;
;; German Switzerland: Schweizer Radio und Fernsehen (SRF)
;; French Switzerland: Radio télévision suisse (RTS)
;; Italian Switzerland: Radiotelevisione svizzera di lingua italiana (RSI)
;; Romansh: Radiotelevisiun Svizra Rumantscha (RTR)
;;
;; I'm not splitting these into separate carriers like I did with the stations
;; under ARD.  While that made it simpler to implement ARD's member carriers,
;; Radio F itself became more complicated, prompting the recent major refactor.
;; I'd prefer make the carriers a difficult to parse rather than the other way
;; around.
;;
;; Note: this carrier list does not include Radio Swiss Pop, as it will
;; change ownership to the private media company CH Media on 5 January, 2027.
;; CH Media is Switzerland franchise of Virgin Radio, which is about half
;; a step above iHeartRadio in terms of modern day radio. This makes it
;; a station that Radio F will definitely NOT feature.


;;; Code:

;; == PLISTS ====================================

(defconst radio-f--ssr-carrier
  '(:native "SRG SSR"
    :carrier ssr
    :api radio-f--ssr-api-url
    :l1-stream radio-f--ssr-l1-stream
    :l2-stream radio-f--ssr-l2-stream
    :l3-stream radio-f--ssr-l3-stream
    :processor radio-f--ssr-processor
    :timer 120)
  "Metadata for the SSR carrier.")

(defconst radio-f--ssr-stations
  '((srf-1
     :name "SRF 1" :id "20002156/srf1" :meta srf
     :key "69e8ac16-4327-4af4-b873-fd5cd6e895a7" :urn "srf"
     :l3 "srf1" :www radio-f--srf-www-url :web "radio-srf-1")
    (srf-2-kultur
     :name "SRF 2 Kultur" :id "20002157/srf2" :meta srf
     :key "c8537421-c9c5-4461-9c9c-c15816458b46" :urn "srf"
     :l3 "srf2" :www radio-f--srf-www-url :web "radio-srf-2")
    (srf-3
     :name "SRF 3" :id "20002158/srf3" :meta srf
     :key "dd0fa1ba-4ff6-4e1a-ab74-d7e49057d96f" :urn "srf"
     :l3 "srf3" :www radio-f--srf-www-url :web "radio-srf-3")
    (srf-4-news
     :name "SRF 4 News" :id "20002159/srf4news" :meta srf
     :key "ee1fb348-2b6a-4958-9aac-ec6c87e190da" :urn "srf"
     :l3 "srf4news" :www radio-f--srf-www-url :web "radio-srf-4-news")
    (srf-musikwelle
     :name "SRF Musikwelle" :id "20002160/srfmw" :meta srf
     :key "a9c5c070-8899-46c7-ac27-f04f1be902fd" :urn "srf"
     :l3 "srf4mw" :www radio-f--srf-www-url :web "radio-srf-musikwelle")
    (srf-virus
     :name "Radio SRF Virus" :id "20002161/srfvirus" :meta srf
     :key "66815fe2-9008-4853-80a5-f9caaffdf3a9" :urn "srf"
     :l3 "srfvirus" :www radio-f--srf-www-url :web "radio-srf-virus")
    (rts-premiere
     :name "RTS Première" :id "20002177/la-1ere"
     :meta rts :key "3262320" :urn "rts"
     :l3 "la-1ere" :www radio-f--rts-www-url :web "rts-premiere")
    (rts-espace-2
     :name "RTS E Space 2" :id "20002178/espace-2"
     :meta rts :key "3262362" :urn "rts"
     :l3 "epsace-2" :www radio-f--rts-www-url :web "rts-epsace2")
    (rts-couleur-3
     :name "RTS Couleur 3" :id "20002179/couleur-3"
     :meta rts :key "3262363" :urn "rts" :l3 "rts-couleur3"
     :l3 "couleur-3" :www radio-f--rts-www-url :web "rts-couleur3")
    (rts-option-musique
     :name "RTS Option Musique" :id "20002180/option-musique"
     :meta rts :key "3262364" :urn "rts"
     :www radio-f--rts-www-url :web "rts-option-musique"
     :l3 "option-musique")
    (rsi-rete-uno
     :name "RSI Rete Uno" :id "20002174/reteuno"
     :meta rsi :key "livestream_ReteUno" :urn "rsi"
     :l3 "reteuno" :www radio-f--rts-www-url :web "rete-uno")
    (rsi-rete-due
     :name "RSI Rete Due" :id "20002175/retedue"
     :meta rsi :key "livestream_ReteDue" :urn "rsi"
     :l3 "retedue" :www radio-f--rts-www-url :web "rete-due")
    (rsi-rete-tre
     :name "RSI Rete Tre" :id "20002176/retetre"
     :meta rsi :key "livestream_ReteTre" :urn "rsi"
     :l3 "retetre" :www radio-f--rts-www-url :web "rete-tre")
    (rtr
     :name "Radio RTR" :id "20002162/rr" :meta rtr :l3 "rr"
     :key "a029e818-77a5-4c2e-ad70-d573bb865e31" :urn "rtr"
     :www "https://www.rtr.ch/audio/radio-live"
     :processor radio-f--rtr-processor))
  "Station-specific metadata for SSR.")

;; == API URLS ==========

(defconst radio-f--ssr-api-url
  "https://il.srgssr.ch/integrationlayer/2.1/mediaComposition/byUrn/urn:<<urn>>:audio:<<key>>"
  "Template to retrieve JSON metadata for SSR stations.")

;; (defconst radio-f--ssr-track-api-url
;;   "https://www.srf.ch/programm/radio-api/onair/<<urn>>"
;;     "Recipe used to retrieve JSON track data from the SRF.")


;; == WEB URL ==========

(defconst radio-f--srf-www-url
  "https://www.srf.ch/<<web>>/"
  "URL template for SRF station home pages.")

(defconst radio-f--rts-www-url
  "https://www.rts.ch/<<web>>/"
  "URL template for RTS station home pages.")

(defconst radio-f--rsi-www-url
  "https://www.rsi.ch/<<web>>/"
  "URL template for RSI station home pages.")

;; == STREAM URLS =======

(defconst radio-f--ssr-l1-stream
  "https://stxt5-audiostreaming.akamaized.net/hls/live/<<id>>/master.m3u8"
  "Template for SSR Level One audio stream playback.")

(defconst radio-f--ssr-l2-stream
  "https://stxt5-audiostreaming.akamaized.net/hls/live/<<id>>/variant-192.m3u8"
  "Template for SSR Level Two audio stream playback.")

(defconst radio-f--ssr-l3-stream
  "https://stream.srg-ssr.ch/srgssr/<<l2>>/mp3/128"
  "Template for SSR Level Three audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--ssr-processor (data station)
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (meta (plist-get station :meta))
         (chapter (cdr (assoc "chapterList" data)))
         (episode (cdr (assoc "episode" data)))
         (now (aref chapter 0))
         (start (cdr (assoc "date" now)))
         (artist (cdr (assoc "vendor" now)))
         (title (cdr (assoc "title" now)))
         (image-url (cdr (assoc "imageUrl" episode)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s|%s" artist title start))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (start      . ,start)
      (artist     . ,artist)
      (title      . ,title)
      (timer      . ,timer)
      (visual-url . ,image-url))))

(defun radio-f--rtr-processor (data station)
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (chapter (cdr (assoc "chapterList" data)))
         (show (cdr (assoc "show" data)))
         (now (aref chapter 0))
         (start (cdr (assoc "date" now)))
         (artist (cdr (assoc "vendor" now)))
         (title (cdr (assoc "title" now)))
         (image-url (cdr (assoc "podcastImageUrl" show)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (start      . ,start)
      (artist     . ,artist)
      (title      . ,title)
      (timer      . ,timer)
      (visual-url . ,image-url))))


(provide 'radio-f-ssr)

;;; radio-f-ssr.el ends here
