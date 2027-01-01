;;; radio-f-radio-france.el --- Radio France carrier for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Sat 22 Aug 26
;; Keywords: hypermedia, network, streaming, radio, Radio France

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
;; Radio France carrier for Radio F.
;; 79 stations.


;;; Code:

(defconst radio-f--radio-france-carrier
  '(:native "Radio France"
    :carrier radio-france
    :api radio-f--radio-france-api-url
    :l1-stream radio-f--radio-france-l1-stream
    :l2-stream radio-f--radio-france-l2-stream
    :l3-stream radio-f--radio-france-l3-stream
    :www radio-f--radio-france-www-url
    :processor radio-f--radio-france-processor
    :timer 20)
  "Carrier metadata for Radio France.")

(defconst radio-f--radio-france-stations
  '((fip ;; Fip runs programs that aren't recognized in the new_apprf_fip endpoint.
     :name "FIP" :id "7"
     :tag "fip" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "titres-diffuses"
     :mp3-server "direct" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (franceinter
     :name "France Inter" :id "1"
     :tag "franceinter" :endpoint "new_apprf_inter"
     :web "franceinter" :web-suffix "grille-programmes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata info :visual "assets/radio-france/france-inter.webp")
    (franceinfo
     :name "France Info" :id "2"
     :tag "franceinfo" :endpoint "new_apprf_info"
     :web "franceinfo" :web-suffix "titre-diffuses"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata info :visual "assets/radio-france/france-info.webp")
    (francemusique
     :name "France Musique" :id "4"
     :tag "francemusique" :endpoint "new_apprf_musique"
     :web "francemusique" :web-suffix "grille-programmes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (franceculture
     :name "France Culture" :id "5"
     :tag "franceculture" :endpoint "new_apprf_culture"
     :web "franceculture" :web-suffix "grille-programmes\#live"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-culture.webp")
    (mouv
     :name "Mouv'" :id "6"
     :tag "mouv" :endpoint "new_apprf_mouv"
     :web "mouv" :web-suffix "titres-diffuses"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/mouv.webp")
    (fiprock
     :name "FIP Rock" :id "64"
     :tag "fiprock" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-rock"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipjazz
     :name "FIP Jazz" :id "65"
     :tag "fipjazz" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-jazz"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipgroove
     :name "FIP Groove" :id "66"
     :tag "fipgroove" :endpoint "new_apprf_fip"
     :web "fipg" :web-suffix "radio-groove"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipmonde
     :name "FIP Monde" :id "69"
     :tag "fipworld" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-monde"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipnouveautes
     :name "FIP Nouveautés" :id "70"
     :tag "fipnouveautes" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-nouveautes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipreggae
     :name "FIP Reggae" :id "71"
     :tag "fipreggae" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-reggae"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipelectro
     :name "FIP Electro" :id "74"
     :tag "fipelectro" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-electro"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipmetal
     :name "FIP Metal" :id "77"
     :tag "fipmetal" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-metal"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fippop
     :name "FIP Pop" :id "78"
     :tag "fippop" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-pop"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fiphiphop
     :name "FIP Hip-Hop" :id "95"
     :tag "fiphiphop" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-hip-hop"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipsacre
     :name "FIP Sacré Français!" :id "96"
     :tag "fipsacrefrancais" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-sacre-francais"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    (fipcultes
     :name "FIP Cultes" :id "709"
     :tag "fipcultes" :endpoint "new_apprf_fip"
     :web "fip" :web-suffix "radio-cultes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/fip.webp")
    ;; The ici stations have their home page set by a cookie,
    ;; so it's not possible to browse to them directly.  Send
    ;; the user to /francebleu so they may select their
    ;; preferred station.
    (ici-rcfm ;; Corsica.  You just know Napoleon would never have used vi.
     :name "ici RCFM" :id "11"
     :tag "fbfrequenzamora" :endpoint "new_apprf_bleu"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-rcfm.webp")
    (ici-alsace
     :name "ici Alsace" :id "12"
     :tag "fbalsace" :endpoint "new_apprf_bleu"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-alsace.webp")
    (ici-armorique
     :name "ici Armorique" :id "13"
     :tag "fbarmorique" :endpoint "new_apprf_bleu"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-amorique.webp")
    (ici-auxerre
     :name "ici Auxerre" :id "14"
     :tag "fbauxerre" :endpoint "new_apprf_bleu"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-auxerre.webp")
    (ici-bearn
     :name "ici Bearn" :id "15"
     :endpoint "new_apprf_bleu" :tag "fbbearn"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-bearn.webp")
    (ici-belfort
     :name "ici Belfort-Montbéliard" :id "16"
     :endpoint "new_apprf_bleu" :tag "fbbelfort"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-belfort-montbeliard.webp")
    (ici-berry
     :name "ici Berry" :id "17"
     :endpoint "new_apprf_bleu" :tag "fbberry"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-berry.webp")
    (ici-besancon
     :name "ici Besançon" :id "18"
     :endpoint "new_apprf_bleu" :tag "fbbesancon"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-besancon.webp")
    (ici-bourgogne
     :name "ici Bourgogne" :id "19"
     :endpoint "new_apprf_bleu" :tag "fbbourgogne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-bourgogne.webp")
    (ici-breizh
     :name "ici Breizh Izel" :id "20"
     :endpoint "new_apprf_bleu" :tag "fbbreizizel"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-breizh-izel.webp")
    (ici-champagne
     :name "ici Champagne-Ardenne" :id "21"
     :endpoint "new_apprf_bleu" :tag "fbchampagne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-champagne.webp")
    (ici-cotentin
     :name "ici Cotentin" :id "22"
     :endpoint "new_apprf_bleu" :tag "fbcotentin"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-cotentin.webp")
    (ici-creuse
     :name "ici Creuse" :id "23"
     :endpoint "new_apprf_bleu" :tag "fbcreuse"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-creuse.webp")
    (ici-drome
     :name "ici Drôme Ardèche" :id "24"
     :endpoint "new_apprf_bleu" :tag "fbdromeardeche"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-drome.webp")
    (ici-gardlozere
     :name "ici Gard Lozère" :id "25"
     :endpoint "new_apprf_bleu" :tag "fbgardlozere"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-gard-lozere.webp")
    (ici-gascogne
     :name "ici Gascogne" :id "26"
     :endpoint "new_apprf_bleu" :tag "fbgascogne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-gascogne.webp")
    (ici-gironde
     :name "ici Gironde" :id "27"
     :endpoint "new_apprf_bleu" :tag "fbgironde"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-gironde.webp")
    (ici-herault
     :name "ici Hérault" :id "28"
     :endpoint "new_apprf_bleu" :tag "fbherault"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-herault.webp")
    (ici-isere
     :name "ici Isère" :id "29"
     :endpoint "new_apprf_bleu" :tag "fbisere"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-isere.webp")
    (ici-larochelle
     :name "ici La Rochelle" :id "30"
     :endpoint "new_apprf_bleu" :tag "fblarochelle"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-la-rochelle.webp")
    (ici-limousin
     :name "ici Limousin" :id "31"
     :endpoint "new_apprf_bleu" :tag "fblimousin"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-limousin.webp")
    (ici-loireocean
     :name "ici Loire Océan" :id "32"
     :endpoint "new_apprf_bleu" :tag "fbloireocean"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-loire-ocean.webp")
    (ici-southlorraine
     :name "ici Lorraine \(ici-Meurthe-et-Moselle et Vosges\)" :id "33"
     :endpoint "new_apprf_bleu" :tag "fbsudlorraine"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-sud-lorraine.webp")
    (ici-mayenne
     :name "ici Mayenne" :id "34"
     :endpoint "new_apprf_bleu" :tag "fbmayenne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-mayenne.webp")
    (ici-north
     :name "ici Nord" :id "36"
     :endpoint "new_apprf_bleu" :tag "fbnord"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-nord.webp")
    (ici-lowernormandy
     :name "ici Normandie (ici-Calvados - Orne)" :id "37"
     :endpoint "new_apprf_bleu" :tag "fbbassenormandie"
     :web "francebleu":web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-normandie.webp")
    (ici-uppernormandy
     :name "ici Normandie \(ici-Seine-Maritime - Eure\)" :id "38"
     :endpoint "new_apprf_bleu" :tag "fbhautenormandie"
     :web "francebleu" :web-suffix nil
     :metadata ici :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-normandie.webp")
    (ici-orleans
     :name "ici Orléans" :id "39"
     :endpoint "new_apprf_bleu" :tag "fborleans"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-orleans.webp")
    (ici-regionauvergne
     :name "ici Pays d'Auvergne" :id "40"
     :endpoint "new_apprf_bleu" :tag "fbpaysdauvergne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-pays-dauvergne.webp")
    (ici-regionbasque
     :name "ici Pays Basque" :id "41"
     :endpoint "new_apprf_bleu" :tag "fbpaysbasque"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-pays-basque.webp")
    (ici-regiondesavoie
     :name "ici Pays de Savoie" :id "42"
     :endpoint "new_apprf_bleu" :tag "fbpaysdesavoie"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-pays-de-savoie.webp")
    (ici-perigord
     :name "ici Périgord" :id "43"
     :endpoint "new_apprf_bleu" :tag "fbperigord"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-perigord.webp")
    (ici-picardie
     :name "ici Picardie" :id "44"
     :endpoint "new_apprf_bleu" :tag "fbpicardie"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-picardie.webp")
    (ici-provence
     :name "ici Provence" :id "45"
     :endpoint "new_apprf_bleu" :tag "fbprovence"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-provence.webp")
    (ici-roussillon
     :name "ici Roussillon" :id "46"
     :endpoint "new_apprf_bleu" :tag "fbroussillon"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-roussillon.webp")
    (ici-touraine
     :name "ici Touraine" :id "47"
     :endpoint "new_apprf_bleu" :tag "fbtouraine"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-touraine.webp")
    (ici-vaucluse
     :name "ici Vaucluse" :id "48"
     :endpoint "new_apprf_bleu" :tag "fbvaucluse"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-vaucluse.webp")
    (ici-azur
     :name "ici Azur" :id "49"
     :endpoint "new_apprf_bleu" :tag "fbazur"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-azur.webp")
    (ici-northlorraine
     :name "ici Lorraine \(ici-Moselle et Pays Haut\)" :id "50"
     :endpoint "new_apprf_bleu" :tag "fblorrainenord"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-lorraine.webp")
    (ici-poitou
     :name "ici Poitou" :id "54"
     :endpoint "new_apprf_bleu" :tag "fbpoitou"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-poitou.webp")
    (ici-paris
     :name "ici Paris Île-de-France" :id "68"
     :endpoint "new_apprf_bleu" :tag "fb1071"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-paris-ile-de-france.webp")
    (ici-elsass ;; Elsass is a web-only version of Alsace.
     :name "ici Elsass" :id "90"
     :endpoint "new_apprf_bleu" :tag "fbelsass"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-elsass.webp")
    (ici-maine
     :name "ici Maine" :id "91"
     :endpoint "new_apprf_bleu" :tag "fbmaine"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-maine.webp")
    (ici-toulouse
     :name "ici Occitanie" :id "92"
     :endpoint "new_apprf_bleu" :tag "fbtoulouse"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-occitanie.webp")
    (ici-saintetienne
     :name "ici Saint-Étienne Loire" :id "93"
     :endpoint "new_apprf_bleu" :tag "fbstetienne"
     :web "francebleu" :web-suffix nil
     :mp3-server "direct" :mp3-domain "francebleu"
     :metadata ici :visual "assets/radio-france/ici-saint-etienne-loire.webp")
    (fm-ceasy
     :name "France Musique Classique Easy" :id "401"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueeasyclassique"
     :web "francemusique" :web-suffix "radio-classique-easy"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-cplus
     :name "France Classique Plus" :id "402"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueclassiqueplus"
     :web "francemusique" :web-suffix "radio-classique-plus"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-concerts
     :name "France Musique Concerts" :id "403"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueconcertsradiofrance"
     :web "francemusique" :web-suffix "grille-programmes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-world
     :name "Ocora Musiques du Monde" :id "404"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueocoramonde"
     :web "francemusique" :web-suffix "radio-ocora"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-lajazz
     :name "France Musique La Jazz" :id "405"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiquelajazz"
     :web "francemusique" :web-suffix "radio-jazz"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-contemporary
     :name "France Musique La Contemporaine" :id "406"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiquelacontemporaine"
     :web "francemusique" :web-suffix "radio-musiques-contemporaine"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-film
     :name "Musique de Films" :id "407"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiquelabo"
     :web "francemusique" :web-suffix "radio-musiques-films"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-baroque
     :name "France Musique La Baroque" :id "408"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiquebaroque"
     :web "francemusique" :web-suffix "radio-musiques-baroque"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-opera
     :name "France Musique Opéra" :id "409"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueopera"
     :web "francemusique" :web-suffix "radio-opera"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-pianozen
     :name "France Musique Piano Zen" :id "410"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiquepianozen"
     :web "francemusique" :web-suffix "radio-musiques-baroque"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (fm-clove
     :name "France Musique Classique Love" :carrier radio-france :id "411"
     :endpoint "new_apprf_webradio_common_layout" :tag "francemusiqueclassiquelove"
     :web "francemusique" :web-suffix "radio-classique-love"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-musique.webp")
    (inter-music
     :name "La musique d\'Inter" :id "1101"
     :endpoint "new_apprf_webradio_common_layout" :tag "franceinterlamusiqueinter"
     :web "francemusique" :web-suffix "la-musique-inter"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-inter.webp")
    (inter-kids
     :name "Mon petit France Inter" :carrier radio-france :id "1102"
     :endpoint "new_apprf_webradio_common_layout" :tag "monpetitfranceinter"
     :web "podcasts" :web-suffix "enfants"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-inter.webp")
    (inter-toddlers
     :name "Mon tout petit France Inter" :id "1103"
     :endpoint "new_apprf_webradio_common_layout" :tag "montoutpetitfranceinter"
     :web "podcasts" :web-suffix "enfants"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-inter.webp")
    (inter-100-french
     :name "100% Chanson Française" :id "5601"
     :endpoint "transistor_musical_player" :tag "fbchansonfrancaise"
     :web "francebleu" :web-suffix "grille-programmes"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-inter.webp")
    (inter-eighties
     :name "100% années 80" :id "5602"
     :endpoint "transistor_musical_player" :tag "fb100pour100annees80"
     :web "francebleu" :web-suffix "chansons-annees-80"
     :mp3-server "icecast" :mp3-domain "radiofrance"
     :metadata inter :visual "assets/radio-france/france-inter.webp"))
  "Station specific metadate for Radio France.")


;; == API URLs ==================================

(defconst radio-f--radio-france-api-url
  "https://api.radiofrance.fr/livemeta/live/<<id>>/<<endpoint>>"
  "Template used to retrieve JSON data from Radio France")

(defconst radio-f--radio-france-l1-stream
  "https://stream.radiofrance.fr/<<tag>>/<<tag>>_hifi.m3u8?id=radiofrance"
  "Template used to return a level one audio stream for playback.")

(defconst radio-f--radio-france-l2-stream
  "https://icecast.radiofrance.fr/<<tag>>-hifi.aac?id=radiofrance"
  "Template used to return a level two stream for playback.")

(defconst radio-f--radio-france-l3-stream
  "https://<<mp3-server>>.<<mp3-domain>>.fr/live/<<tag>>-midfi.mp3"
  "Template used to return a level three audio stream for playback.")

(defconst radio-f--radio-france-www-url
  "https://www.radiofrance.fr/<<web>>/<<web-suffix>>"
  "Template used to return a station's URL on the Radio France web site.")


;; == Helper Functions ==========================

(defun radio-f--view-radio-france-artwork-in-browser ()
  "Show full-sized Radio France artwork in the user's web browser."
  (interactive)
  (let* ((image (alist-get 'visual-url radio-f--current-track-info))
         (url (replace-regexp-in-string "400x400\\'" "raw" image)))
    (browse-url url)))


;; == Processing ================================

;; Radio France loves to send out "trash" JSON objects, sometimes *during
;; a playing track*, where the values have placeholder info like "Le
;; direct" or the UUID for the Fip logo.  Throw away the whole object.

(defun radio-f--ordures-p (object)
  "Return non-nil when OBJECT contains unusable metadata.

OBJECT refers to a JSON object or vector of objects."
  (seq-some
   (lambda (entry)
     (member (cdr entry)
             '("45be9789-3ee1-419a-b03e-f2670e125b1b")))
   object))

(defun radio-f--radio-france-processor (data station)
  "Process Radio France DATA for STATION."
  (let* ((now (cdr (assoc "now" data)))
         (timer (plist-get station :timer))
         ;; First, make an empty alist that looks like this:
         (metadata (plist-get station :metadata)))
    ;; Throw out the entire object should it contain the no-no words.
    (unless (radio-f--ordures-p now)
      ;; Fill in all the values that are the same from schema to schema.
      (setq-local name    (plist-get station :name)
                  artist  (cdr (assoc "firstLine" now))
                  title   (cdr (assoc "secondLine" now))
                  start   (cdr (assoc "startTime" now))
                  end     (cdr (assoc "endTime" now))
                  item-id (cdr (assoc "stepId" now)))
      ;; Do the exceptions.
      (cond
       ((memq metadata '(inter ici fip))
        (setq-local visual-url
                    (format
                     "https://www.radiofrance.fr/pikapi/images/%s/400x400"
                     (cdr (assoc "cover" now)))))
       ((eq metadata 'info)
        (setq-local visual-url
                    (format
                     "https://www.radiofrance.fr/pikapi/images/%s/400x400"
                     (cdr (assoc "cover_square" now))))))
      ;; Fill in the returned values.  Postmaster takes it from there.
      `((name       . ,name)
        (item-id    . ,item-id)
        (artist     . ,artist)
        (title      . ,title)
        (start      . ,start)
        (end        . ,end)
        (timer      . ,timer)
        (visual-url . ,visual-url)))))

(provide 'radio-f-radio-france)

;; radio-f--radio-france.el ends here
