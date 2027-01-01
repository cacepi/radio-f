;;; radio-f-yle.el --- YLE plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sun 27 Sep 26
;; Keywords: hypermedia, network, streaming, radio, Finland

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
;; Yle (Finland), 29 stations.
;;
;; Also includes a stream for the Ålands Radio Live. As this station is in
;; the Ålands semiautonomous region it legally it is not part of Yle. But
;; since 1) it is a public station "within" Finland, and 2) I don't wish
;; to add another single station carrier, it goes here.
;;

;;; Code:


;; == STATION PLIST =====

(defconst radio-f--yle-carrier
  '(:native "Yleisradio Oy"
    :carrier yle
    :api radio-f--yle-api-url
    :l1-stream radio-f--yle-l1-stream
    :l2-stream radio-f--yle-l2-stream
    :l3-stream radio-f--yle-l3-stream
    :www radio-f--yle-www-url
    :processor radio-f--yle-processor
    :timer 30)
  "Metadata for the Yle carrier.")

(defconst radio-f--yle-stations
  '((yle-radio-1
     :name "Yle Radio 1" :id "yleradio1"
     :key "869" :l3 "YleRadio1"
     :visual "assets/yle/yle-radio-1.webp")
    (yle-radio-suomi
     :name "Yle Radio Suomi" :id "ylers"
     :key "871" :l3 "YleRS"
     :visual "assets/yle/yle-radio-suomi.webp")
    (yle-radio-suomi-hameenlinna
     :name "Yle Radio Suomi Hämeenlinna" :id "ylers-hml"
     :key "879" :l3 "YleHML"
     :visual "assets/yle/yle-radio-suomi-hameenlinna.webp")
    (yle-radio-suomi-joensuu
     :name "Yle Radio Suomi Joensuu" :id "ylers-joensuu"
     :key "880" :l3 "YleJoensuu"
     :visual "assets/yle/yle-radio-suomi-joensuu.webp")
    (yle-radio-suomi-jyvaskyla
     :name "Yle Radio Suomi Jyväskylä" :id "ylers-jkl"
     :key "881" :l3 "YleJKL"
     :visual "assets/yle/yle-radio-suomi-jyvaskyla.webp")
    (yle-radio-suomi-kajaani
     :name "Yle Radio Suomi Kajaani" :id "yle-kajaani"
     :key "882" :l3 "YleKajaani"
     :visual "assets/yle/yle-radio-suomi-kajaani.webp")
    (yle-radio-suomi-kokkola
     :name "Yle Radio Suomi Kokkola" :id "ylers-kokkola"
     :key "884" :l3 "YleKokkola"
     :visual "assets/yle/yle-radio-suomi-kokkola.webp")
    (yle-radio-suomi-kotka
     :name "Yle Radio Suomi Kotka" :id "ylers-kotka"
     :key "885" :l3 "YleKotka"
     :visual "assets/yle/yle-radio-suomi-kotka.webp")
    (yle-radio-suomi-kuopio
     :name "Yle Radio Suomi Kuopio" :id "ylers-kuopio"
     :key "886" :l3 "YleKuopio"
     :visual "assets/yle/yle-radio-suomi-kuopio.webp")
    (yle-radio-suomi-lahti
     :name "Yle Radio Suomi Lahti" :id "yle-lahti"
     :key "887" :l3 "YleLahti"
     :visual "assets/yle/yle-radio-suomi-lahti.webp")
    (yle-radio-suomi-lappeenranta
     :name "Yle Radio Suomi Lappeenranta" :id "yle-lpr"
     :key "888" :l3 "YleLpr"
     :visual "assets/yle/yle-radio-suomi-lappeenranta.webp")
    (yle-radio-suomi-mikkeli
     :name "Yle Radio Suomi Mikkeli" :id "yle-mikkeli"
     :key "889" :l3 "YleMikkeli"
     :visual "assets/yle/yle-radio-suomi-mikkeli.webp")
    (yle-radio-suomi-oulu
     :name "Yle Radio Suomi Oulu" :id "yle-oulu"
     :key "890" :l3 "YleOulu"
     :visual "assets/yle/yle-radio-suomi-oulu.webp")
    (yle-radio-suomi-pori
     :name "Yle Radio Suomi Pori" :id "yle-pori"
     :key "891" :l3 "YlePori"
     :visual "assets/yle/yle-radio-suomi-pori.webp")
    (yle-radio-suomi-rovaniemi
     :name "Yle Radio Suomi Rovaniemi" :id "yle-rovaniemi"
     :key "892" :l3 "YleRovaniemi"
     :visual "assets/yle/yle-radio-suomi-rovaniemi.webp")
    (yle-radio-suomi-seinajoki
     :name "Yle Radio Suomi Seinäjoki" :id "yle-skl"
     :key "900" :l3 "YleSeinajoki"
     :visual "assets/yle/yle-radio-suomi-seinajoki.webp")
    (yle-radio-suomi-tampere
     :name "Yle Radio Suomi Tampere" :id "yle-tampere"
     :key "893" :l3 "YleTampere"
     :visual "assets/yle/yle-radio-suomi-tampere.webp")
    (yle-radio-suomi-turku
     :name "Yle Radio Suomi Turku" :id "yle-turku"
     :key "894" :l3 "YleTurku"
     :visual "assets/yle/yle-radio-suomi-turku.webp")
    (yle-radio-suomi-vaasa
     :name "Yle Radio Suomi Vaasa" :id "yle-vaasa"
     :key "901" :l3 "YleVaasa"
     :visual "assets/yle/yle-radio-suomi-vaasa.webp")
    (yle-ylex
     :name "Yle YleX" :id "ylex"
     :key "870" :l3 "YleX"
     :visual "assets/yle/yle-ylex.webp")
    (yle-klassinen
     :name "Yle Klassinen" :id "yleklassinen"
     :key "872" :l3 "YleKlassinen"
     :visual "assets/yle/yle-klassinen.webp")
    (yle-x3m
     :name "Yle X3M" :id "ylex3m"
     :key "877" :l3 "YleX3M"
     :visual "assets/yle/yle-x3m.webp")
    (yle-vega-helsinki
     :name "Yle VEGA Huvudstadsregionen" :id "ylevega"
     :key "878" :l3 "YleX3M"
     :visual "assets/yle/yle-vega.webp")
    (yle-vega-vastnyland
     :name "Yle VEGA Västnyland" :id "ylevega-vastnyland"
     :key "896" :l3 "YleX3M"
     :visual "assets/yle/yle-vega.webp")
    (yle-vega-alboland
     :name "Yle VEGA Ålboland" :id "ylevega-alboland"
     :key "898" :l3 "YleX3M"
     :visual "assets/yle/yle-vega.webp")
    (yle-vega-osterbotten
     :name "Yle VEGA Österbotten" :id "ylevega-osterbotten"
     :key "897" :l3 "YleX3M"
     :visual "assets/yle/yle-vega.webp")
    (yle-vega-ostnyland
     :name "Yle VEGA Östnyland" :id "ylevega-ostnyland"
     :key "895" :l3 "YleX3M"
     :visual "assets/yle/yle-vega.webp")
    (yle-sami
     :name "Yle Sämi" :id "ylesami" :key "899" :l3 "YleSami"
     :visual "assets/yle/yle-sami-radio.webp")
    (yle-alands-radio-live
     :name "Ålands Radio Live"
     :l1-stream radio-f--yle-alands-l1-stream
     :l2-stream nil
     :l3-stream nil
     :visual "assets/yle/alands-radio-live.webp"))
  "Input data used by the URL templates to retrieve metadata, stream types, and web
links for the presentation views.")

;; == API URLS ==========

(defconst radio-f--yle-api-url
  "https://areena.api.yle.fi/v1/ui/players/yle-radio-1.json?language=fi&client=yle-areena-web&v=10&country=US&areenaAb=aa0&app_id=areena-web-items&app_key=wlTs5D9OjIdeS9krPzRQR4I1PYVzoazN"
  "Template to retrieve metadata for Yle streams")

(defconst radio-f--yle-www-url
  "https://areena.yle.fi/podcastit/opas"
  "Homepage for the Yle carrier.")


;; == STREAM URLS =======

(defconst radio-f--yle-l1-stream ;; AAC, 256kbps
  "https://yleradiolive5.akamaized.net/hls/live/20000<<key>>/<<id>>/master.m3u8"
  "Template used for Yle Level One audio stream playback.")

(defconst radio-f--yle-l2-stream ;; AAC, 256kpbs
  "https://yleradiolive5.akamaized.net/hls/live/20000<<key>>/<<id>>/256/variant.m3u8"
  "Template for Yle Level Two audio stream playback.")

(defconst radio-f--yle-l3-stream ;; MP3, 128kpbs
  "https://icecast.live.yle.fi/radio/<<l3>>/icecast.audio"
  "Template for Yle Level Three audio stream playback.")

(defconst radio-f--yle-alands-l1-stream ;; Ogg Vorbis
  "https://stream.alandsradio.ax/stream.ogg"
  "Template for an Ålands Radio Live Level One audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--yle-processor (data station)
  "Process Yle Radio DATA for STATION."
  (let* ((name (plist-get station :name))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" visual-id name))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,name)
      ;; (title      . ,title)
      ;; (start      . ,start)
      ;; (end        . ,end)
      (visual-id . ,visual-id))))

(provide 'radio-f-yle)

;; radio-f-yle.el ends here
