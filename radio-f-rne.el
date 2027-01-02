;;; radio-f-rne.el --- RNE plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Fri 13 Nov 26
;; Keywords: hypermedia, network, streaming, radio, Spain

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
;; Rne (Spain) plugin for Radio F: 83 Stations.
;;
;; Uses Radioplayer API for local stations, as the RNE API doesn't
;; support them.
;;
;; Rne Radio Exterior is the second most heard station on Earth, after
;; the BBC's World service.
;;
;; Also includes the station Radio Ukraine, as part of the Suspilne
;; program.

;; https://www.rtve.es/play/radio/colecciones/play-radio-informativos-territoriales-rne/258/
;; https://www.rtve.es/play/audios/andalucia-informativos/
;; https://www.rtve.es/play/audios/aragon-informativos/

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rne-carrier
  '(:native "Radio Nacional de España"
    :carrier rne
    :l1-stream radio-f--rne-radio-l1-stream
    :l2-stream radio-f--rne-radio-l2-stream
    :api radio-f--rne-api-url
    :processor radio-f--rne-processor
    :timer 20)
  "Metadata for the Rne carrier.")

(defconst radio-f--rne-stations
  '((rne-national
     :name "Radio Nacional de España" :id "rne1"
     :station "R1" :web "rnenacional" :key "501"
     :visual "assets/rne/rne-nacional.webp")
    (rne-clasica
     :name "Rne Radio Clásica" :id "rnerc"
     :station "R2" :web "rneclasica" :key "502"
     :l2-stream radio-f--radio-nacional-l2-stream
     :visual "assets/rne/rne-clasica-logo.webp")
    (rne-radio-3
     :name "Rne Radio 3" :id "rner3" :stream "rne_r3"
     :station "R1" :web "rne3" :key "503"
     :l2-stream radio-f--radio-nacional-l2-stream
     :visual "assets/rne/rne-radio-3-logo.webp")
    (rne-radio-5
     :name "Rne Radio 5" :id "rne5"
     :station "R1" :web "rne5" :key "504"
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-exterior
     :name "Rne Radio Exterior de España" :id "ree"
     :station "R6" :web "rneree" :key "505"
     :visual "assets/rne/rne-ree.webp")
    (rne-radio-1-madrid
     :name "Rne Madrid" :id "rne1" :stream "rne1"
     :station "R1" :web "rne1_madrid" :key "506"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-canarias
     :name "Rne Canarias" :id "cnr" :stream "rne1"
     :station "R1" :web "rne1_canarias" :key "508"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-baleares
     :name "Rne Baleares" :id "bal" :stream "rne1"
     :station "R1" :web "rne1_baleares" :key "510"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-galicia
     :name "Rne Galicia" :id "gal" :stream "rne1"
     :station "R1" :web "rne1_galicia" :key "512"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-asturias
     :name "Rne Asturias" :id "ast" :stream "rne1"
     :station "R1" :web "rne1_asturias" :key "514"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-cantabria
     :name "Rne Cantabria" :id "ctb" :stream "rne1"
     :station "R1" :web "rne1_cantabria" :key "516"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-pais-vasco
     :name "Rne País Vasco" :id "eus" :stream "rne1"
     :station "R1" :web "rne1_paisvasco" :key "517"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-cataluna
     :name "Rne Cataluña" :id "cat" :stream "rne1"
     :station "R1" :web "rne1_cataluna" :key "520"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-navarra
     :name "Rne Navarra" :id "nav" :stream "rne1"
     :station "R1" :web "rne1_navarra" :key "523"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-aragon
     :name "Rne Aragón" :id "ara" :stream "rne1"
     :station "R1" :web "rne1_aragon" :key "525"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-valencia
     :name "Rne Valencia" :id "val" :stream "rne1"
     :station "R1" :web "rne1_valencia" :key "527"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-castilla
     :name "Rne Castilla y León" :id "cyl" :stream "rne1"
     :station "R1" :web "rne1_castillaleon" :key "529"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-la-mancha
     :name "Rne Castilla La Mancha" :id "clm" :stream "rne1"
     :station "R1" :web "rne1_castillamancha" :key "531"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-extremadura
     :name "Rne Extremadura" :id "ext" :stream "rne1"
     :station "R1" :web "rne1_extremadura" :key "533"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-andalucia
     :name "Rne Andalucía" :id "and" :stream "rne1"
     :station "R1" :web "rne1_andalucia" :key "534"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-la-rioja
     :name "Rne La Rioja" :id "rio" :stream "rne1"
     :station "R1" :web "rne1_larioja" :key "536"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-murcia
     :name "Rne Murcia" :id "mur" :stream "rne1"
     :station "R1" :web "rne1_murcia" :key "538"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-ceuta
     :name "Rne Ceuta" :id "ceu" :stream "rne1"
     :station "R1" :web "rne1_ceuta" :key "579"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-1-melilla
     :name "Rne Melilla" :id "mel" :stream "rne1"
     :station "R1" :web "rne1_melilla" :key "580"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-4
     :name "Rne Radio 4" :id "rner4"
     :station "R4" :web "rne4" :key "522"
     :visual "assets/rne/rne-nacional.webp")
    (rne-radio-5-madrid
     :name "Rne Radio 5 Madrid" :id "mad" :stream "rne5"
     :station "R5" :web "rne5_madrid" :key "507"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-tenerife
     :name "Rne Radio 5 Tenerife" :id "ten" :stream "rne5"
     :station "R5" :web "rne5_tenerife" :key "509"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-palma
     :name "Rne Radio 5 Palma" :id "pmi" :stream "rne5"
     :station "R5" :web "rne5_palma" :key "511"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-coruna
     :name "Rne Radio 5 Coruna" :id "lcg" :stream "rne5"
     :station "R5" :web "rne5_coruna" :key "513"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-oviedo
     :name "Rne Radio 5 Ovieda" :id "ast" :stream "rne5"
     :station "R5" :web "rne5_ovieda" :key "515"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-santander
     :name "Rne Radio 5 Santander" :id "ctb" :stream "rne5"
     :station "R5" :web "rne5_santander" :key "517"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-vitoria
     :name "Rne Radio 5 Vitoria" :id "vit" :stream "rne5"
     :station "R5" :web "rne5_vitoria" :key "519"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-barcelona
     :name "Rne Radio 5 Barcelona" :id "bcn" :stream "rne5"
     :station "R5" :web "rne5_barcelona" :key "521"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-pamplona
     :name "Rne Radio 5 Pamplona" :id "nav" :stream "rne5"
     :station "R5" :web "rne5_pamplona" :key "524"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-zaragoza
     :name "Rne Radio 5 Zaragoza" :id "zgz" :stream "rne5"
     :station "R5" :web "rne5_zaragoza" :key "526"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-valencia
     :name "Rne Radio 5 Valencia" :id "vlc" :stream "rne5"
     :station "R5" :web "rne5_valencia" :key "528"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-valladolid
     :name "Rne Radio 5 Valladolid" :id "vll" :stream "rne5"
     :station "R5" :web "rne5_valladolid" :key "530"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-toledo
     :name "Rne Radio 5 Toledo" :id "tol" :stream "rne5"
     :station "R5" :web "rne5_toledo" :key "532"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-sevilla
     :name "Rne Radio 5 Sevilla" :id "sev" :stream "rne5"
     :station "R5" :web "rne5_sevilla" :key "535"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-legorno
     :name "Rne Radio 5 Logroño" :id "rio" :stream "rne5"
     :station "R5" :web "rne5_legrono" :key "537"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-murcia
     :name "Rne Radio 5 Murica" :id "mur" :stream "rne5"
     :station "R5" :web "rne5_murcia" :key "539"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-ceuta
     :name "Rne Radio 5 Ceuta" :id "ceu" :stream "rne5"
     :station "R5" :web "rne5_ceuta" :key "540"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-las-palmas
     :name "Rne Radio 5 Las Palmas" :id "lpa" :stream "rne5"
     :station "R5" :web "rne5_laspalmas" :key "541"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-santiago
     :name "Rne Radio 5 Santiago" :id "stg" :stream "rne5"
     :station "R5" :web "rne5_santiago" :key "542"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-lugo
     :name "Rne Radio 5 Lugo" :id "lug" :stream "rne5"
     :station "R5" :web "rne5_lugo" :key "543"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-ponte-vedra
     :name "Rne Radio 5 Ponte Vedra" :id "ptv" :stream "rne5"
     :station "R5" :web "rne5_pontevedra" :key "544"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-orense
     :name "Rne Radio 5 Orense" :id "ore" :stream "rne5"
     :station "R5" :web "rne5_orense" :key "545"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-vigo
     :name "Rne Radio 5 Vigo" :id "vig" :stream "rne5"
     :station "R5" :web "rne5_vigo" :key "546"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-san-sebastian
     :name "Rne Radio 5 San Sebastian" :id "don" :stream "rne5"
     :station "R5" :web "rne5_sansebastian" :key "547"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-bilbao
     :name "Rne Radio 5 Bilbao" :id "bil" :stream "rne5"
     :station "R5" :web "rne5_bilbao" :key "548"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-gerona
     :name "Rne Radio 5 Gerona" :id "ger" :stream "rne5"
     :station "R5" :web "rne5_gerona" :key "549"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-lerida
     :name "Rne Radio 5 Lerida" :id "ler" :stream "rne5"
     :station "R5" :web "rne5_lerida" :key "550"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-tarragona
     :name "Rne Radio 5 Tarragona" :id "tar" :stream "rne5"
     :station "R5" :web "rne5_tarragona" :key "551"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-teruel
     :name "Rne Radio 5 Teruel" :id "ter" :stream "rne5"
     :station "R5" :web "rne5_teruel" :key "552"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-huesca
     :name "Rne Radio 5 Huesca" :id "osc" :stream "rne5"
     :station "R5" :web "rne5_huesca" :key "553"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-castellon
     :name "Rne Radio 5 Castellon" :id "cas" :stream "rne5"
     :station "R5" :web "rne5_castellon" :key "554"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-alicante
     :name "Rne Radio 5 Alicante" :id "ali" :stream "rne5"
     :station "R5" :web "rne5_alicante" :key "555"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-leon
     :name "Rne Radio 5 Leon" :id "leo" :stream "rne5"
     :station "R5" :web "rne5_leon" :key "556"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-zamora
     :name "Rne Radio 5 Zamora" :id "zam" :stream "rne5"
     :station "R5" :web "rne5_zamora" :key "557"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-salamanca
     :name "Rne Radio 5 Salamanca" :id "sal" :stream "rne5"
     :station "R5" :web "rne5_salamanca" :key "558"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-ponferrada
     :name "Rne Radio 5 Ponferrada" :id "pfr" :stream "rne5"
     :station "R5" :web "rne5_ponferrada" :key "559"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-soria
     :name "Rne Radio 5 Soria" :id "sor" :stream "rne5"
     :station "R5" :web "rne5_soria" :key "560"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-avila
     :name "Rne Radio 5 Avila" :id "avi" :stream "rne5"
     :station "R5" :web "rne5_avila" :key "561"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-burgos
     :name "Rne Radio 5 Burgos" :id "bur" :stream "rne5"
     :station "R5" :web "rne5_burgos" :key "562"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-palencia
     :name "Rne Radio 5 Palencia" :id "pal" :stream "rne5"
     :station "R5" :web "rne5_palencia" :key "563"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-segovia
     :name "Rne Radio 5 Segovia" :id "seg" :stream "rne5"
     :station "R5" :web "rne5_segovia" :key "564"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-guadalajara
     :name "Rne Radio 5 Guadalajara" :id "gua" :stream "rne5"
     :station "R5" :web "rne5_guadalajara" :key "565"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-ciudad-real
     :name "Rne Radio 5 Ciudad Real" :id "cdr" :stream "rne5"
     :station "R5" :web "rne5_ciudadreal" :key "566"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-cuenca
     :name "Rne Radio 5 Cuenca" :id "cue" :stream "rne5"
     :station "R5" :web "rne5_cuenca" :key "567"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-albacete
     :name "Rne Radio 5 Albacete" :id "alb" :stream "rne5"
     :station "R5" :web "rne5_albacete" :key "568"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-caceres
     :name "Rne Radio 5 Caceres" :id "cce" :stream "rne5"
     :station "R5" :web "rne5_caceres" :key "569"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-gijon
     :name "Rne Radio 5 Gijon" :id "gij" :stream "rne5"
     :station "R5" :web "rne5_gijon" :key "570"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-badajoz
     :name "Rne Radio 5 Badajoz" :id "mer" :stream "rne5"
     :station "R5" :web "rne5_badajoz" :key "571"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-cordoba
     :name "Rne Radio 5 Cordóba" :id "cor" :stream "rne5"
     :station "R5" :web "rne5_cordoba" :key "572"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-jaen
     :name "Rne Radio 5 Jaen" :id "jae" :stream "rne5"
     :station "R5" :web "rne5_jaen" :key "573"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-huelva
     :name "Rne Radio 5 Huelva" :id "onu" :stream "rne5"
     :station "R5" :web "rne5_huelva" :key "574"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-cadiz
     :name "Rne Radio 5 Cadiz" :id "cad" :stream "rne5"
     :station "R5" :web "rne5_cadiz" :key "575"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-malaga
     :name "Rne Radio 5 Malaga" :id "mal" :stream "rne5"
     :station "R5" :web "rne5_malaga" :key "576"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-granada
     :name "Rne Radio 5 Granada" :id "gra" :stream "rne5"
     :station "R5" :web "rne5_granada" :key "577"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-almeria
     :name "Rne Radio 5 Almeria" :id "alm" :stream "rne5"
     :station "R5" :web "rne5_almeria" :key "578"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-melilla
     :name "Rne Radio 5 Melilla" :id "mel" :stream "rne5"
     :station "R5" :web "rne5_melilla" :key "581"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-5-cartagena
     :name "Rne Radio 5 Cartagena" :id "crt" :stream "rne5"
     :station "R5" :web "rne5_cartagena" :key "582"
     :api radio-f--rne-regional-api-url
     :processor radio-f--rne-regional-processor
     :visual "assets/rne/rne-radio-5.webp")
    (rne-radio-suspilne-ukraine
     :name "Rne Radio Suspilne Ukraine"
     :station "rukr" :web "rnerukr"
     :api nil
     :timer nil
     :l1-stream radio-f--rne-suspilne-l1-stream
     :l2-stream nil
     :processor radio-f--rne-rukr-processor
     :visual "https://css2.rtve.es/css/rtve.directos/imagenes/rne-rukr.jpg"))
    "Station metadata for the Rne carrier.")


;; == API URLS ==========

(defconst radio-f--rne-api-url
  "https://www.rtve.es/servicios/programasRadio/<<station>>.json?emision=ahora-sig"
  "Template to retrieve metadata for Rne streams.")

(defconst radio-f--rne-regional-api-url
  "https://mapi.radioplayer.cloud/api/es/public/service/<<key>>"
  "Template to retrieve general Rne station metadata.")

(defconst radio-f--rne-www-url
 "https://www.rtve.es/radioplayer/emisoras/<<web>>/"
 "URL template for Rne station web pages.")


;; == STREAM URLS =======

(defconst radio-f--rne-radio-l1-stream ;; AAC
  "https://dispatcher.rndfnk.com/crtve/<<stream>>/<<id>>/aac/high?rp_source=1"
  "Template used to return a Rne Radio 1 Level One audio stream for playback.")

(defconst radio-f--rne-radio-l2-stream ;; MP3
  "https://rnelivestream.rtve.es/<<stream>>/<<id>>/master.m3u8"
  "Template used to return a Rne Radio 5 Level Two audio stream for playback.")

(defconst radio-f--rne-nacional-l1-stream ;; MP3
  "https://rtvelivestream.rtve.es/rtvesec/rne/<<stream>>_main.m3u8"
  "Template used to return a Rne Radio 5 Level Two audio stream for playback.")

(defconst radio-f--rne-nacional-l2-stream ;; MP3
  "https://rnelivestream.rtve.es/<<id>>/main/128/seglist.m3u8"
  "Template used to return a Rne Radio 5 Level Two audio stream for playback.")

;; https://rtvelivestream.rtve.es/rtvesec/rne/rne_r1_main.m3u8
;; https://rnelivestream.rtve.es/rne5/main/128/seglist.m3u8

(defconst radio-f--rne-suspilne-l1-stream
  "https://rnelivestream.rtve.es/rneoca/oca5/master.m3u8"
  "Template used to return a Rne Radio Suspilne Ukraine Level one audio
stream for playback.")


;; == PROCESSORS ================================

(defun radio-f--rne-rukr-processor (data station)
  "Process RNE JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name visual-id))))
    `((name       . ,name)
      (timer      . ,timer)
      (item-id    . ,item-id)
      (artist     . ,name)
      (visual-url . ,visual-id))))


(defun radio-f--rne-regional-processor (data station)
  "Process RNE JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (artist (cdr (assoc "serviceName" data)))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist visual-id))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (timer      . ,timer)
      ;; (title      . ,title)
      ;; (start      . ,start)
      ;; (end        . ,end)
      (visual-url . ,visual-id))))

(defun radio-f--rne-processor (data station)
  "Process RNE JSON DATA provided by ARD Audiothek for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (data (cdr (assoc "emisiones" data)))
         (zero (aref data 0))
         (programas (cdr (assoc "programas" zero)))
         (items (cdr (assoc "items" programas)))
         (now (aref items 0))
         (artist (plist-get station :name))
         (title (cdr (assoc "nombre" now)))
         (start (cdr (assoc "hora" now)))
         (end (cdr (assoc "horaFin" now)))
         (visual-id (plist-get station :visual))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name visual-id))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,name)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (timer      . ,timer)
      (visual-url . ,visual-id))))


(provide 'radio-f-rne)

;; radio-f-rne.el ends here
