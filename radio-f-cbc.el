;;; radio-f-cbc.el --- CBC plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sun 1 Nov 26
;; Localewords: hypermedia, network, streaming, radio, Canada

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
;; CBC plugin for Radio F: 68 Stations.
;; Only English language ATM: the ICI stations have a different JSON scheme.
;; Still trying to figure out how it's organized.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--cbc-carrier
  '(:carrier cbc
    :api radio-f--cbc-api-url
    :l1-stream radio-f--cbc-l1-stream
    :l2-stream radio-f--cbc-l2-stream
    :www radio-f--cbc-www-url
    :processor radio-f--cbc-processor
    :timer 20)
  "Carrier metadata for the CBC.")

(defconst radio-f--cbc-stations
  '((one-calgary ;; ALBERTA/MOUNTAIN
     :name "Radio One Calgary" :station "1" :id "2041039"
     :l1-tag "ES_R1MCG" :l2-tag "CBR1FM_CBC" :locale "calgary"
     :visual "assets/cbc/r1-calgary.webp")
    (one-edmonton
     :name "Radio One Edmonton" :station "1" :id "2041041"
     :l1-tag "ES_R1MED" :l2-tag "CBXAM_CBC" :locale "edmonton"
     :visual "assets/cbc/r1-edmonton.webp")
    (one-kamloops ;; BRITISH COLUMBIA/PACIFIC
     :name "Radio One Kamloops" :station "1" :id "2041048"
     :l1-tag "ES_R1PKP" :l2-tag "CBYKFM_CBC" :locale "kamloops"
     :visual "assets/cbc/r1-kamloops.webp")
    (one-kelowna
     :name "Radio One Kelowna" :station "1" :id "2041047"
     :l1-tag "ES_R1PKE" :l2-tag "CBTKFM_CBC" :locale "kelowna"
     :visual "assets/cbc/r1-kelowna.webp")
    (one-prince-george
     :name "Radio One Prince George" :station "1" :id "2041049"
     :l1-tag "ES_R1PPR" :l2-tag "CBYGFM_CBC" :locale "prince_george"
     :visual "assets/cbc/r1-prince-george.webp")
    (one-vancouver
     :name "Radio One Vancouver" :station "1" :id "2041042"
     :l1-tag "ES_R1PVC" :l2-tag "CBU2FM_CBC" :locale "vancouver"
     :visual "assets/cbc/r1-vancouver.webp")
    (one-victoria
     :name "Radio One Victoria" :station "1" :id "2041051"
     :l1-tag "ES_R1PVI" :l2-tag "CBCVFM_CBC" :locale "victoria"
     :visual "assets/cbc/r1-victoria.webp")
    (one-winnipeg ;; MANITOBA/CENTRAL
     :name "Radio One Winnipeg" :station "1" :id "2040991"
     :l1-tag "ES_R1CWP" :l2-tag "CBWAM_CBC" :locale "winnipeg"
     :visual "assets/cbc/r1-winnipeg.webp")
    (one-fredericton ;; NEW BRUNSWICK/ATLANTIC
     :name "Radio One Fredericton" :station "1" :id "2040986"
     :l1-tag "ES_R1AFR" :l2-tag "CBZFFM_CBC" :locale "fredericton"
     :visual "assets/cbc/r1-fredericton.webp")
    (one-moncton
     :name "Radio One Moncton" :station "1" :id "2040989"
     :l1-tag "ES_R1AMC" :l2-tag "CBAMFM_CBC" :locale "moncton"
     :visual "assets/cbc/r1-moncton.webp")
    (one-saint-john
     :name "Radio One Saint John" :station "1" :id "2040988"
     :l1-tag "ES_R1ASB" :l2-tag "CBDFM_CBC" :locale "saint_john"
     :visual "assets/cbc/r1-saint-john.webp")
    (one-corner-brook ;; NEWFOUNDLAND AND LABRADOR/ATLANTIC
     :name "Radio One Corner Brook" :station "1" :id "2041044"
     :l1-tag "ES_R1NCR" :l2-tag "CBYAM_CBC" :locale "corner_brook"
     :visual "assets/cbc/r1-corner-brook.webp")
    (one-goose-bay
     :name "Radio One Goose Bay" :station "1" :id "2041045"
     :l1-tag "ES_R1NGN" :l2-tag "CFGB_CBC" :locale "labrador"
     :visual "assets/cbc/r1-goose-bay.webp")
    (one-grand-falls
     :name "Radio One Grand Falls" :station "1" :id "2041046"
     :l1-tag "ES_R1NGN" :l2-tag "CBN2_CBC" :locale "grand_falls_gander"
     :visual "assets/cbc/r1-grand-falls.webp")
    (one-st-johns
     :name "Radio One St. John's" :station "1" :id "2040987"
     :l1-tag "ES_R1NSN" :l2-tag "CBN1_CBC" :locale "st_johns"
     :visual "assets/cbc/r1-saint-johns.webp")
    (one-inuvik ;; NORTHWEST TERRITORIES/MOUNTAIN
     :name "Radio One Inuvik" :station "1" :id "2041042"
     :l1-tag "ES_R1MNN" :l2-tag "CHAK_CBC" :locale "inuvik"
     :visual "assets/cbc/r1-inuvik.webp")
    (one-yellowknife
     :name "Radio One Yellowknife" :station "1" :id "2041043"
     :l1-tag "ES_R1MNS" :l2-tag "CFYKFM_CBC" :locale "yellow_knife"
     :visual "assets/cbc/r1-yellowknife.webp")
    (one-halifax ;; NOVA SCOTIA/ATLANTIC
     :name "Radio One Halifax" :station "1" :id "2040987"
     :l1-tag "ES_R1AHF" :l2-tag "CBHA_CBC" :locale "halifax"
     :visual "assets/cbc/r1-halifax.webp")
    (one-sydney
     :name "Radio One Sidney" :station "1" :id "2040990"
     :l1-tag "ES_R1ASY" :l2-tag "CBIS_CBC" :locale "sydney"
     :visual "assets/cbc/r1-sydney.webp")
    (one-iqaluit ;; NUNAVUT/MOUNTAIN
     :name "Radio One Iqaluit (Nunavut)" :station "1" :id "2040993"
     :l1-tag "ES_R1EIQ" :l2-tag "CFFB_CBC" :locale "iqaluit"
     :visual "assets/cbc/r1-iqaluit.webp")
    (one-kenora ;; ONTARIO/CENTRAL
     :name "Radio One Kenora" :station "1" :id "2097862"
     :l1-tag "ES_R1CKN" :l2-tag "CBTKFM_CBC" :locale "kenora"
     :visual "assets/cbc/r1-kenora.webp")
    (one-barrie ;; ONTARIO/EASTERN
     :name "Radio One Barrie" :station "1" :id "2041032"
     :l1-tag "ES_R1ERI" :l2-tag "CBCOFM_CBC" :locale "barrie"
     :visual "assets/cbc/r1-barrie.webp")
    (one-kingston
     :name "Radio One Kingston" :station "1" :id "2040994"
     :l1-tag "ES_R1EKI" :l2-tag "CBCKFM_CBC" :locale "kingston"
     :visual "assets/cbc/r1-kingston.webp")
    (one-kitchener-waterloo
     :name "Radio One Kitchener-Waterloo" :station "1" :id "2040995"
     :l1-tag "ES_R1EKW" :l2-tag "CBLAFM2_CBC" :locale "kitchener_waterloo"
     :visual "assets/cbc/r1-kitchener-waterloo.webp")
    (one-london
     :name "Radio One London" :station "1" :id "2041029"
     :l1-tag "ES_R1ELD" :l2-tag "CBCLFM_CBC" :locale "london"
     :visual "assets/cbc/r1-london.webp")
    (one-ottawa
     :name "Radio One Ottawa" :station "1" :id "2041037"
     :l1-tag "ES_R1ETT" :l2-tag "CBOFM_CBC" :locale "ottawa"
     :visual "assets/cbc/r1-ottawa.webp")
    (one-peterborough
     :name "Radio One Peterborough" :station "1" :id "2041033"
     :l1-tag "ES_R1ERI1" :l2-tag "CBCPFM_CBC" :locale "peterborough"
     :visual "assets/cbc/r1-peterborough.webp")
    (one-sudbury
     :name "Radio One Sudbury" :station "1" :id "2041034"
     :l1-tag "ES_R1ESU" :l2-tag "CBCSFM_CBC" :locale "sudbury"
     :visual "assets/cbc/r1-sudbury.webp")
    (one-thunder-bay
     :name "Radio One Thunder Bay" :station "1" :id "2041035"
     :l1-tag "ES_R1ETH" :l2-tag "CBQTFM_CBC" :locale "thunderbay"
     :visual "assets/cbc/r1-thunder-bay.webp")
    (one-toronto
     :name "Radio One Toronto" :station "1" :id "2041036"
     :l1-tag "ES_R1ETR" :l2-tag "CBLAFM_CBC" :locale "toronto"
     :visual "assets/cbc/r1-toronto.webp")
    (one-windsor
     :name "Radio One Windsor" :station "1" :id "2041038"
     :l1-tag "ES_R1EWD" :l2-tag "CBEWFM_CBC" :locale "windsor"
     :visual "assets/cbc/r1-windsor.webp")
    (one-charlottetown ;; PEI/Atlantic
     :name "Radio One Charlottetown" :station "1" :id "2040985"
     :l1-tag "ES_R1ACH" :l2-tag "CBCRFM_CBC" :locale "charlottetown"
     :visual "assets/cbc/r1-charlottetown.webp")
    (one-montreal ;; QUEBEC/EASTERN
     :name "Radio One Montreal" :station "1" :id "2041030"
     :l1-tag "ES_R1EMT" :l2-tag "CBMEFM_CBC" :locale "montreal"
     :visual "assets/cbc/r1-montreal.webp")
    (one-north-quebec
     :name "Radio One Nord Quebec" :station "1" :id "2040992"
     :l1-tag "ES_R1ECB" :l2-tag "CBVEFM_CBC" :locale "nord_quebec"
     :visual "assets/cbc/r1-nord-quebec.webp")
    (one-quebec-city
     :name "Radio One Quebec City" :station "1" :id "2041031"
     :l1-tag "ES_R1EQQ" :l2-tag "CBVEFM_CBC" :locale "quebec_city"
     :visual "assets/cbc/r1-quebec-city.webp")
    (one-regina ;; SASKATCHEWAN/MOUNTAIN
     :name "Radio One Regina" :station "1" :id "2041053"
     :l1-tag "ES_R1SRE" :l2-tag "CBKRFM_CBC" :locale "regina"
     :visual "assets/cbc/r1-regina.webp")
    (one-saskatoon
     :name "Radio One Saskatoon" :station "1" :id "2041054"
     :l1-tag "ES_R1SSA" :l2-tag "CBK1FM_CBC" :locale "kitchener_waterloo"
     :visual "assets/cbc/r1-saskatoon.webp")
    (one-whitehorse ;; YUKON/MOUNTAIN
     :name "Radio One Whitehorse" :station "1" :id "2041052"
     :l1-tag "ES_R1PWH" :l2-tag "CFWH_CBC" :locale "whitehorse"
     :visual "assets/cbc/r1-whitehorse.webp")
    ;; CBC MUSIC
    (cbc-music-calgary ;; ALBERTA/MOUNTAIN
     :name "CBC Music Calgary" :station "2" :id "2041059"
     :l1-tag "ES_R2PVC" :l2-tag "CBR2FM_CBC" :locale "calgary"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-edmonton
     :name "CBC Music Edmonton" :station "2" :id "2041041"
     :l1-tag "ES_R2MED" :l2-tag "CBXAM_CBC" :locale "edmonton"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-kamloops ;; BRITISH COLUMBIA/PACIFIC
     :name "CBC Music Kamloops" :station "2" :id "2041048"
     :l1-tag "ES_R2PKP" :l2-tag "CBYKFM_CBC" :locale "kamloops"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-kelowna
     :name "CBC Music Kelowna" :station "2" :id "2041047"
     :l1-tag "ES_R2PKE" :l2-tag "CBTKFM_CBC" :locale "kelowna"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-prince-george
     :name "CBC Music Prince George" :station "2" :id "2041049"
     :l1-tag "ES_R2PPR" :l2-tag "CBYGFM_CBC" :locale "prince_george"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-vancouver
     :name "CBC Music Vancouver" :station "2" :id "2041050"
     :l1-tag "ES_R2PVC" :l2-tag "CBU2FM_CBC" :locale "vancouver"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-victoria
     :name "CBC Music Victoria" :station "2" :id "2041051"
     :l1-tag "ES_R2PVI" :l2-tag "CBCVFM_CBC" :locale "victoria"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-winnipeg ;; MANITOBA/CENTRAL
     :name "CBC Music Winnipeg" :station "2" :id "2040991"
     :l1-tag "ES_R2CWP" :l2-tag "CBWAM_CBC" :locale "winnipeg"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-fredericton ;; NEW BRUNSWICK/ATLANTIC
     :name "CBC Music Fredericton" :station "2" :id "2040986"
     :l1-tag "ES_R2AFR" :l2-tag "CBZFFM_CBC" :locale "fredericton"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-moncton
     :name "CBC Music Moncton" :station "2" :id "2040989"
     :l1-tag "ES_R2AMC" :l2-tag "CBAMFM_CBC" :locale "moncton"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-saint-john
     :name "CBC Music Saint John" :station "2" :id "2040988"
     :l1-tag "ES_R2ASB" :l2-tag "CBDFM_CBC" :locale "saint_john"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-corner-brook ;; NEWFOUNDLAND AND LABRADOR/ATLANTIC
     :name "CBC Music Corner Brook" :station "2" :id "2041044"
     :l1-tag "ES_R2NCR" :l2-tag "CBYAM_CBC" :locale "corner_brook"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-goose-bay
     :name "CBC Music Goose Bay" :station "2" :id "2041045"
     :l1-tag "ES_R2NGN" :l2-tag "CFGB_CBC" :locale "labrador"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-grand-falls
     :name "CBC Music Grand Falls" :station "2" :id "2041046"
     :l1-tag "ES_R2NGN" :l2-tag "CBN2_CBC" :locale "grand_falls_gander"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-st-johns
     :name "CBC Music St. John's" :station "2" :id "2040987"
     :l1-tag "ES_R2NSN" :l2-tag "CBN1_CBC" :locale "st_johns"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-inuvik ;; NORTHWEST TERRITORIES/MOUNTAIN
     :name "CBC Music Inuvik" :station "2" :id "2041042"
     :l1-tag "ES_R2MNN" :l2-tag "CHAK_CBC" :locale "inuvik"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-yellowknife
     :name "CBC Music Yellowknife" :station "2" :id "2041043"
     :l1-tag "ES_R2MNS" :l2-tag "CFYKFM_CBC" :locale "yellow_knife"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-halifax ;; NOVA SCOTIA/ATLANTIC
     :name "CBC Music Halifax" :station "2" :id "2040987"
     :l1-tag "ES_R2AHF" :l2-tag "CBHA_CBC" :locale "halifax"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-sydney
     :name "CBC Music Sidney" :station "2" :id "2040990"
     :l1-tag "ES_R2ASY" :l2-tag "CBIS_CBC" :locale "sydney"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-iqaluit ;; NUNAVUT/MOUNTAIN
     :name "CBC Music Iqaluit (Nunavut)" :station "2" :id "2040993"
     :l1-tag "ES_R2EIQ" :l2-tag "CFFB_CBC" :locale "iqaluit"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-kenora ;; ONTARIO/CENTRAL
     :name "CBC Music Kenora" :station "2" :id "2097862"
     :l1-tag "ES_R2CKN" :l2-tag "CBTKFM_CBC" :locale "kenora"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-barrie ;; ONTARIO/EASTERN
     :name "CBC Music Barrie" :station "2" :id "2041032"
     :l1-tag "ES_R2ERI" :l2-tag "CBCOFM_CBC" :locale "barrie"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-kingston
     :name "CBC Music Kingston" :station "2" :id "2040994"
     :l1-tag "ES_R2EKI" :l2-tag "CBCKFM_CBC" :locale "kingston"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-kitchener-waterloo
     :name "CBC Music Kitchener-Waterloo" :station "2" :id "2040995"
     :l1-tag "ES_R2EKW" :l2-tag "CBLAFM2_CBC" :locale "kitchener_waterloo"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-london
     :name "CBC Music London" :station "2" :id "2041029"
     :l1-tag "ES_R2ELD" :l2-tag "CBCLFM_CBC" :locale "london"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-ottawa
     :name "CBC Music Ottawa" :station "2" :id "2041037"
     :l1-tag "ES_R2ETT" :l2-tag "CBOFM_CBC" :locale "ottawa"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-peterborough
     :name "CBC Music Peterborough" :station "2" :id "2041033"
     :l1-tag "ES_R2ERI1" :l2-tag "CBCPFM_CBC" :locale "peterborough"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-sudbury
     :name "CBC Music Sudbury" :station "2" :id "2041034"
     :l1-tag "ES_R2ESU" :l2-tag "CBCSFM_CBC" :locale "sudbury"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-thunder-bay
     :name "CBC Music Thunder Bay" :station "2" :id "2041035"
     :l1-tag "ES_R2ETH" :l2-tag "CBQTFM_CBC" :locale "thunderbay"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-toronto
     :name "CBC Music Toronto" :station "2" :id "2041036"
     :l1-tag "ES_R2ETR" :l2-tag "CBLAFM_CBC" :locale "toronto"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-windsor
     :name "CBC Music Windsor" :station "2" :id "2041038"
     :l1-tag "ES_R2EWD" :l2-tag "CBEWFM_CBC" :locale "windsor"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-charlottetown ;; PEI/Atlantic
     :name "CBC Music Charlottetown" :station "2" :id "2040985"
     :l1-tag "ES_R2ACH" :l2-tag "CBCRFM_CBC" :locale "charlottetown"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-montreal ;; QUEBEC/EASTERN
     :name "CBC Music Montreal" :station "2" :id "2041030"
     :l1-tag "ES_R2EMT" :l2-tag "CBMEFM_CBC" :locale "montreal"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-north-quebec
     :name "CBC Music Nord Quebec" :station "2" :id "2040992"
     :l1-tag "ES_R2ECB" :l2-tag "CBVEFM_CBC" :locale "nord_quebec"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-quebec-city
     :name "CBC Music Quebec City" :station "2" :id "2041031"
     :l1-tag "ES_R2EQQ" :l2-tag "CBVEFM_CBC" :locale "quebec_city"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-regina ;; SASKATCHEWAN/MOUNTAIN
     :name "CBC Music Regina" :station "2" :id "2041053"
     :l1-tag "ES_R2SRE" :l2-tag "CBKRFM_CBC" :locale "regina"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-saskatoon
     :name "CBC Music Saskatoon" :station "2" :id "2041054"
     :l1-tag "ES_R2SSA" :l2-tag "CBK1FM_CBC" :locale "kitchener_waterloo"
     :visual "assets/cbc/cbc-music.webp")
    (cbc-music-whitehorse ;; YUKON/MOUNTAIN
     :name "CBC Music Whitehorse" :station "2" :id "2041052"
     :l1-tag "ES_R2PWH" :l2-tag "CFWH_CBC" :locale "whitehorse"
     :visual "assets/cbc/cbc-music.webp")
    (ici-cote-nord
     :name "ICI Première - Côte-Nord" :station "3" :id "2041052"
     :l1-tag "P-2QSEP0_SEP" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-quebec
     :name "ICI Première - Québec" :station "3" :id "2006953"
     :l1-tag "P-2QQUE0_QUE" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-estrie
     :name "ICI Première - Estrie" :station "3" :id "2006971"
     :l1-tag "P-2QSHE0_SHE" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-alberta
     :name "ICI Première - Alberta" :station "3" :id "2006949"
     :l1-tag "P-2AEDM0_EDM" :l2-tag "CBK1FM_CBC" :locale "13"
     :visual "assets/cbc/cbc-music.webp")
    (ici-windsor
     :name "ICI Première - Windsor" :station "3" :id "2006976"
     :l1-tag "P-2OWDR0_WDR" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-manitoba
     :name "ICI Première - Manitoba" :station "3" :id "2006977"
     :l1-tag "P-2MWIN0_WIN" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-toronto
     :name "ICI Première - Toronto" :station "3" :id "2006973"
     :l1-tag "P-2OTOR0_TOR" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-montreal
     :name "ICI Première - Montréal" :station "3" :id "2006635"
     :l1-tag "P-2QMTL0_MTL" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-saskatchewan
     :name "ICI Première - Saskatchewan" :station "3" :id "2006954"
     :l1-tag "P-2SREG0_REG" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-nouvelle-ecosse
     :name "ICI Première - Nouvelle-Écosse" :station "3" :id "2006950"
     :l1-tag "P-2EMCT2_HAL" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-colombie-brittanique
     :name "ICI Première - Colombie-Brittanique" :station "3" :id "2006975"
     :l1-tag "P-2BVAN0_VAN" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-bas-saint-laurent
     :name "ICI Première - Bas-Saint-Laurent" :station "3" :id "2006651"
     :l1-tag "P-2QRIM0_RIM" :l2-tag "CBK1FM_CBC" :locale "20"
     :visual "assets/cbc/cbc-music.webp")
    (ici-nouveau-brunswick
     :name "ICI Première - Nouveau-Brunswick" :station "3" :id "2006952"
     :l1-tag "P-2EMCT0_MCT" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-nord-ontario
     :name "ICI Première - Nord de l'Ontario" :station "3" :id "2006972"
     :l1-tag "P-2OSUB0_SUB" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-mauricie–centre-quebec
     :name "ICI Première - Mauricie–Centre-du-Québec" :station "3" :id "2006974"
     :l1-tag "P-2QTRV0_TRV" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-ile-prince-edouard
     :name "ICI Première - Île-du-Prince-Édouard" :station "3" :id "2006948"
     :l1-tag "P-2EMCT3_CHR" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-abitibi-temiscamingue
     :name "ICI Première - Abitibi-Témiscamingue" :station "3" :id "2006955"
     :l1-tag "P-2QROU0_ROU" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-saguenay–lac-saint-jean
     :name "ICI Première - Saguenay–Lac-Saint-Jean" :station "3" :id "2006969"
     :l1-tag "P-2QSAG0_SAG" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-terre-neuve-et-labrador
     :name "ICI Première - Terre-Neuve-et-Labrador" :station "3" :id "2006950"
     :l1-tag "P-2EMCT2_HAL" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp")
    (ici-gaspesie–iles-madeleine
     :name "ICI Première - Gaspésie–Îles-de-la-Madeleine" :station "3" :id "2006951"
     :l1-tag "P-2QMAT0_MAT" :l2-tag "CBK1FM_CBC" :locale "8"
     :visual "assets/cbc/cbc-music.webp"))
  "Station-specific metadata for the CBC carrier.")


;; == WEB URL ==========

(defconst radio-f--cbc-www-url
  "https://www.cbc.ca/listen/live-radio/schedule/<<station>>/<<locale>>"
  "URL Template for CBC station home pages.")


;; == API URLS ==========

(defconst radio-f--cbc-api-url
  "https://www.cbc.ca/listen/api/v1/program-queue/<<station>>/<<locale>>?xcountry=INT"
  "Template to retrieve metadata for CBC Radio.")


;; == STREAM URLS =======

(defconst radio-f--cbc-l1-stream
  "https://cbcradiolive.akamaized.net/hls/live/<<id>>/<<l1-tag>>/master.m3u8"
  "Template for CBC Level One stream playback.")

(defconst radio-f--cbc-l2-stream
  "https://playerservices.streamtheworld.com/api/livestream-redirect/<<l2-tag>>.mp3"
  "Template for CBC Level Two stream playback.")


;; == PROCESSORS ================================

(defun radio-f--cbc-processor (data station)
  "Process CBC JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (data (cdr (assoc "data" data)))
         (now (aref data 0))
         (image (cdr (assoc "image" now)))
         (credits (cdr (assoc "title" now)))
         (artist (cdr (assoc "hostName" now)))
         (title (cdr (assoc "programTitle" now)))
         (start-time (cdr (assoc "epochStart" now)))
         (end-time (cdr (assoc "epochEnd" now)))
         (start (/ start-time 1000))
         (end (/ end-time 1000))
         (image (cdr (assoc "programImage" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url
       . ,(and image
               (replace-regexp-in-string
                "${width}" "600" image t t)
               (replace-regexp-in-string
                "${ratio}" "1x1" image t t))))))

(provide 'radio-f-cbc)

;;; radio-f-cbc.el ends here
