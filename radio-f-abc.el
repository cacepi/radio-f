;; radio-f-abc.el --- ABC plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Fri 13 Nov 26
;; Keywords: hypermedia, network, streaming, radio, ABC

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
;; ABC (Australia) Plugin for Radio F. 79 stations.
;;
;; The JSON for ABC includes the key `isAustralian,' which is true if the artist
;; is from Australia.  As an American, I can admire the patriotism.
;;
;; The sports streams return a 403 error in the US and Canada... maybe geolocked?

;; UTC +8 AWST  Australian Western Standard Time  Perth Fri, 12:40:16 pm
;; UTC +8:45  ACWST Australian Central Western Standard Time  Eucla Fri, 1:25:16 pm
;; UTC +9:30  ACST  Australian Central Standard Time  Darwin  Fri, 2:10:16 pm
;; UTC +10  AEST  Australian Eastern Standard Time  Brisbane  Fri, 2:40:16 pm
;; UTC +10:30 ACDT  Australian Central Daylight Time  Adelaide  Fri, 3:10:16 pm
;; UTC +11  AEDT  Australian Eastern Daylight Time  Sydney  Fri, 3:40:16 pm
;; UTC +11LHDT  Lord Howe Daylight Time Lord Howe Island  Fri, 3:40:16 pm

;;; Code:

;; == STATION PLIST =====

(defconst radio-f--abc-stations
  '((abc-sydney
     :name "ABC Sydney" :carrier abc :id "localsydney"
     :key "LOCAL_SYDNEY" :l2 "2038302/localsydney/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-broken-hill
     :name "ABC Broken Hill" :carrier abc :id "localbrokenhill"
     :key "LOCAL_BROKENHILL" :l2 "2038262/localbrokenhill/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-central-coast
     :name "ABC Central Coast" :carrier abc :id "localcentralcoast"
     :key "LOCAL_CENTRALCOAST" :l2 "2038258/localcentralcoast/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-central-west
     :name "ABC Central West" :carrier abc :id "localcentralwest"
     :key "LOCAL_CENTRALWEST":l2 "2038243/localcentralwest/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-coffs-coast
     :name "ABC Coffs Coast" :carrier abc :id "localcoffscoast"
     :key "LOCAL_COFFSCOAST" :l2 "2038246/localcoffscoast/index.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-illawarra
     :name "ABC Illawarra" :carrier abc :id "localillawarra"
     :key "LOCAL_ILLAWARRA" :l2 "2038245/localillawarra/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-mid-north-coast
     :name "ABC Mid North Coast" :carrier abc :id "localmidnorthcoast"
     :key "LOCAL_MIDNORTHCOAST" :l2 "2038264/localmidnorthcoast/index.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-new-england-north-west
     :name "ABC New England North West" :carrier abc :id "localnewenglandnorthwest"
     :key "LOCAL_NEWENGLANDNORTHWEST" :l2 "2038242/localnewengland/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-newcastle
     :name "ABC Newcastle" :carrier abc :id "localnewcastle"
     :key "LOCAL_NESCASTLE" :l2 "2038306/localnewcastle/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-north-coast
     :name "ABC Nort Coast" :carrier abc :id "localnorthcoast"
     :key "LOCAL_NORTHCOAST" :l2 "2038170/localnorthcoast/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-riverina
     :name "ABC Riverina" :carrier abc :id "localriverina"
     :key "LOCAL_RIVERINA" :l2 "2038241/localriverina/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-southeastnsw
     :name "ABC South East NSW" :carrier abc :id "localsoutheastnsw"
     :key "LOCAL_SOUTHEASTNSW" :l2 "2038247/localsoutheastnsw/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-upper-hunter
     :name "ABC Upper Hunter" :carrier abc :id "localupperhunter"
     :key "LOCAL_UPPERHUNTER" :l2 "2106353/localmuswellbrook/index.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-western-plains
     :name "ABC Western Plains" :carrier abc :id "localwesternplains"
     :key "LOCAL_WESTERNPLAINS" :l2 "2038336/localdubbo/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-canberra
     :name "ABC Canberra" :carrier abc :id "localcanberra"
     :key "LOCAL_CANBERRA" :l2 "2038303/localcanberra/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-darwin
     :name "ABC Darwin" :carrier abc :id "localdarwin"
     :key "LOCAL_DARWIN" :l2 "2038307/localdarwin/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-alice-springs
     :name "ABC Alice Springs" :carrier abc :id "localalicesprings"
     :key "LOCAL_ALICESPRINGS" :l2 "2038339/localalicesprings/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    ;; ABC Katherine is not streamed. Broadcasts include the Outback Rural
    ;; Report at 6:15am CST and this can be heard on the stream from Alice
    ;; Springs. All other programs are streamed via ABC Darwin.
    (abc-ballarat
     :name "ABC Ballarat" :carrier abc :id "localballarat"
     :key "LOCAL_BALLARAT" :l2 "2038263/localballarat/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-central-victoria
     :name "ABC Central Victoria" :carrier abc :id "localcentralvictoria"
     :key "LOCAL_CENTRALVICTORIA" :l2 "2038259/localcentralvic/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-gippsland
     :name "ABC Gippsland" :carrier abc :id "localgippsland"
     :key "LOCAL_GIPPSLAND" :l2 "2038324/localsale/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-goulburn-murray
     :name "ABC Goulburn Murray" :carrier abc :id "localgoulburnmurray"
     :key "LOCAL_GOULBURNMURRAY" :l2 "2038326/localwodonga/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-mildura-swan-hil
     :name "ABC Mildura-Swan Hill" :carrier abc :id "localmilduraswanhill"
     :key "LOCAL_MILDURASWANHILL" :l2 "2038265/localmilduraswanhill/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-shepparton
     :name "ABC Shepparton" :carrier abc :id "localshepparton"
     :key "LOCAL_SHEPPARTON" :l2 "2038249/localshepparton/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-south-west-victoria
     :name "ABC South-West Victoria" :carrier abc :id "localsouthwestvictoria"
     :key "LOCAL_SOUTHWESTVICTORIA" :l2 "2038261/localwesternvic/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-wimmera
     :name "ABC Wimmera" :carrier abc :id "localwimmera"
     :key "LOCAL_WIMMERA" :l2 "2038261/localwesternvic/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-adelaide
     :name "ABC Adelaide" :carrier abc :id "localadelaide"
     :key "LOCAL_ADELAIDE" :l2 "2038298/localadelaide/index.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-eyre-peninsula
     :name "ABC Eyre Peninsula" :carrier abc :id "localeyre"
     :key "LOCAL_EYRE" :l2 "2038152/localeyre/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-north-and-west
     :name "ABC North and West" :carrier abc :id "localnorthandwest"
     :key "LOCAL_NORTHANDWEST" :l2 "2038329/localportpirie/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-riverland
     :name "ABC Riverland" :carrier abc :id "localriverland"
     :key "LOCAL_RIVERLAND" :l2 "2038160/localriverland/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-south-east
     :name "ABC South East" :carrier abc :id "localsoutheast"
     :key "LOCAL_SOUTHEAST" :l2 "2038155/localsoutheastsa/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-hobart
     :name "ABC Hobart" :carrier abc :id "localhobart"
     :key "LOCAL_HOBART" :l2 "2038268/localhobart/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-northern-tasmania
     :name "ABC Northern Tasmania" :carrier abc :id "localnortherntasmania"
     :key "LOCAL_NORTHERNTASMANIA" :l2 "2038356/locallaunceston/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-brisbane
     :name "ABC Brisbane" :carrier abc :id "localbrisbane"
     :key "LOCAL_BRISBANE" :l2 "2038304/localbrisbane/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-capricornia
     :name "ABC Capricornia" :carrier abc :id "localcapricornia"
     :key "LOCAL_CAPRICORNIA" :l2 "2038251/localcapricornia/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-far-north
     :name "ABC Far North" :carrier abc :id "localfarnorth"
     :key "LOCAL_FARNORTH" :l2 "2038337/localcairns/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-gold-coast
     :name "ABC Gold Coast" :carrier abc :id "localgoldcoast"
     :key "LOCAL_GOLDCOAST" :l2 "2038269/localgoldcoast/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-north-queensland
     :name "ABC North Queensland" :carrier abc :id "localnorthqld"
     :key "LOCAL_NORTHQLD" :l2 "2038157/localnorthqld/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-north-west-queensland
     :name "ABC North Queensland" :carrier abc :id "localnorthwestqld"
     :key "LOCAL_NORTHWESTQLD" :l2 "2038331/locallongreach/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-southern-queensland
     :name "ABC Soutern Queensland" :carrier abc :id "localsouthernqld"
     :key "LOCAL_SOUTHERNQLD" :l2 "2038328/localtoowoomba/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-sunshine-coast
     :name "ABC Sunshine Coast" :carrier abc :id "localsunshinecoast"
     :key "LOCAL_SUNSHINECOAST" :l2 "2038156/localsunshine/index.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-tropical-north
     :name "ABC Tropical North" :carrier abc :id "localtropicalnorth"
     :key "LOCAL_TROPICALNORTH" :l2 "2038171/localtropic/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-western-queensland
     :name "ABC Western Queensland" :carrier abc :id "localwesternqld"
     :key "LOCAL_WESTERNQLD" :l2 "2038331/locallongreach/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-wide-bay
     :name "ABC Wide Bay" :carrier abc :id "localwidebay"
     :key "LOCAL_WIDEBAY" :l2 "2038240/localwidebay/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-perth
     :name "ABC Perth" :carrier abc :id "localperth"
     :key "LOCAL_PERTH" :l2 "2038301/localperth/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-esperance
     :name "ABC Esperance" :carrier abc :id "localesperance"
     :key "LOCAL_ESPERANCE" :l2 "2038257/localesperance/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-goldfields
     :name "ABC Goldfields" :carrier abc :id "localgoldfields"
     :key "LOCAL_GOLDFIELDS" :l2 "2038335/localkalgoorlie/masterhq.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-great-southern
     :name "ABC Great Southern" :carrier abc :id "localgreatsouthern"
     :key "LOCAL_GREATSOUTHERN" :l2 "2038250/localgreatsouthern/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-kimberley
     :name "ABC Kimberley" :carrier abc :id "localkimberley"
     :key "LOCAL_KIMBERLEY" :l2 "2038325/localkimberley/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-midwest-and-wheatbelt
     :name "ABC Midwest & Wheatbelt" :carrier abc :id "localmidwestwheatbelt"
     :key "LOCAL_MIDWESTWHEATBELT" :l2 "2038256/localwheatbelt/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-pilbara
     :name "ABC Pilbara" :carrier abc :id "localpilbara"
     :key "LOCAL_PILBARA" :l2 "2038334/localkarratha/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-south-west
     :name "ABC South West" :carrier abc :id "localsouthwestwa"
     :key "LOCAL_SOUTHWESTWA" :l2 "localbunbury/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-news-radio
     :name "ABC News Radio" :carrier abc :id "newsradio"
     :key "NEWS" :l2 "2038334/newsradio/master.m3u8"
     :processor radio-f--abc-news-processor)
    (abc-national-nsw
     :name "ABC Radio National" :carrier abc :id "rnnsw"
     :key "RN_NSW" :l2 "2109448/rnnsw/master.m3u8"
     :processor radio-f--abc-news-processor)
    (abc-national-nt
     :name "ABC Radio National NT" :carrier abc :id "rnnt"
     :key "RN_NT" :l2 "2109449/rnnt/master.m3u8"
     :processor radio-f--abc-news-processor)
    (abc-national-qld
     :name "ABC Radio National QLD" :carrier abc :id "rnqld"
     :key "RN_QLD" :l2 "2109450/rnnsw/master.m3u8"
     :processor radio-f--abc-news-processor)
    (abc-national-sa
     :name "ABC Radio National SA" :carrier abc :id "rnsa"
     :key "RN_SA" :l2 "2109451/rnnsw/master.m3u8"
     :processor radio-f--abc-news-processor)
    ;; Tasmania and Victoria are presumably at the following URIs, but
    ;; as both point to the New South Wales stream, they're commented
    ;; out.  Will leave these here if they do show up in the future.
    ;; (abc-national-tas
    ;;  :name "ABC Radio National Tasmania" :carrier abc :id "rntas"
    ;;  :key "RN_TAS" :l2 "2109452/rntas/master.m3u8"
    ;;  :processor radio-f--abc-news-processor)
    ;; (abc-national-vic
    ;;  :name "ABC Radio National VIC" :carrier abc :id "rnvic"
    ;;  :key "RN_VIC" :l2 "2109453/rnnsw/master.m3u8"
    ;;  :processor radio-f--abc-news-processor)
    (abc-national-wa
     :name "ABC Radio National WA" :carrier abc :id "rnnsw"
     :key "RN_NSW" :l2 "2109454/rnnsw/master.m3u8"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    ;; Same as Radio National, but no L2 stream numbering gap.
    ;; Maybe there really isn't a Tasmania or Victoria National stream?
    ;; Dunno.  Anyway, these carriers have track info, so we using
    ;; different endpoints and different processors.
    (abc-classic-nsw
     :name "ABC Classic NSW" :carrier abc :id "classicnsw" :city "Sydney"
     :track-key "CLASSIC" :key "CLASSIC" :l2 "2108547/classicfmnsw/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor)
    (abc-classic-nt
     :name "ABC Classic NT" :carrier abc :id "classicnt" :city "Darwin"
     :track-key "CLASSIC" :key "CLASSIC_DARWIN" :l2 "2108548/classicnt/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor)
    (abc-classic-qld
     :name "ABC Classic QLD" :carrier abc :id "classicqld" :city "Brisbane"
     :track-key "CLASSIC" :key "CLASSIC_BRISBANE"
     :l2 "2108549/classicfmqld/master.m3u8" :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-classic-sa
     :name "ABC Classic SA" :carrier abc :id "classicsa" :city "Adelaide"
     :track-key "CLASSIC" :key "CLASSIC_ADELAIDE"
     :l2 "2108550/classicfmsa/master.m3u8" :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-classic-wa
     :name "ABC Classic WA" :carrier abc :id "classicwa" :city "Perth"
     :track-key "CLASSIC" :key "CLASSIC_PERTH" :l2 "2108551/classicfmwa/master.m3u8"
     :api radio-f--abc-station-api-url :processor radio-f--abc-processor)
    ;; Single Classic 2 and Jazz streams for all Australia.
    (abc-classic-2
     :name "ABC Classic 2" :carrier abc :id "classic2" :key "CLASSIC2"
     :l2 "2038317/classic2/index.m3u8?source=web"
     :api radio-f--abc-station-api-url
     :processor radio-f--abc-processor)
    (abc-jazz
     :name "ABC Jazz" :carrier abc :id "abcjazz" :key "JAZZ" :track-key "JAZZ"
     :l2 "2108543/abcjazz/master.m3u8" :api radio-f--abc-track-api-url
     :processor radio-f--abc-track-processor :visual "assets/abc/abc-jazz.jpg")
    ;; Same as Classic.
    (abc-triplej-nsw
     :name "ABC Triple J NSW" :carrier abc :id "triplejnsw" :city "Sydney"
     :key "TRIPLEJ" :track-key "TRIPLEJ" :l2 "2109456/triplejnsw/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-triplej.png")
    (abc-triplej-nt
     :name "ABC Triple J NT" :carrier abc :id "triplejnt" :city "Darwin"
     :track-key "TRIPLEJ" :key "TRIPLEJ_DARWIN"
     :l2 "2109457/triplejnt/master.m3u8" :api radio-f--abc-track-api-url
     :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-triplej.png")
    (abc-triplej-qld
     :name "ABC Triple J QLD" :carrier abc :id "triplejqld"
     :city "Brisbane" :track-key "TRIPLEJ" :key "TRIPLEJ_BRISBANE"
     :l2 "2109458/triplejqld/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-triplej.png")
    (abc-triplej-sa
     :name "ABC Triple J SA" :carrier abc :id "triplejsa"
     :city "Adelaide" :track-key "TRIPLEJ" :key "TRIPLEJ_ADELAIDE"
     :l2 "2109459/triplejsa/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-triplej.png")
    (abc-triplej-wa
     :name "ABC Triple J WA" :carrier abc :id "triplejwa"
     :city "Perth" :track-key "TRIPLEJ" :key "TRIPLEJ_PERTH"
     :l2 "2109461/triplejwa/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-triplej.png")
    (abc-triplej-hottest
     :name "ABC Triple J Hottest" :carrier abc :id "triplejhottest"
     :key "H100" :l2 "2109455/triplejhottest/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor)
    (abc-unearthed
     :name "ABC Unearthed" :carrier abc :id "triplejunearthed"
     :key "UNEARTHED" :l2 "2109460/triplejunearthed/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor)
    ;; Same as Triple J.
    (abc-doublej-nsw
     :name "ABC Double J NSW" :carrier abc :id "doublejnsw"
     :city "Sydney" :track-key "DOUBLEJ" :key "DOUBLEJ"
     :l2 "2108567/doublejnsw/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-doublej.jpg")
    (abc-doublej-nt
     :name "ABC Double J NT" :carrier abc :id "doublejnt"
     :city "Darwin" :track-key "DOUBLEJ" :key "DOUBLEJ_DARWIN"
     :l2 "2108580/doublejnt/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-doublej.jpg")
    (abc-doublej-qld
     :name "ABC Double J QLD" :carrier abc :id "doublejqld"
     :city "Brisbane" :track-key "DOUBLEJ" :key "DOUBLEJ_BRISBANE"
     :l2 "2108586/doubleqld/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-doublej.jpg")
    (abc-doublej-sa
     :name "ABC Double J SA" :carrier abc :id "doublejsa"
     :city "Adelaide" :track-key "DOUBLEJ" :key "DOUBLEJ_ADELAIDE"
     :l2 "2108587/doublejsa/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-doublej.jpg")
    (abc-doublej-wa
     :name "ABC Double J WA" :carrier abc :id "doublejwa"
     :city "Perth" :track-key "DOUBLEJ" :key "DOUBLEJ_PERTH"
     :l2 "2108592/doublejwa/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-doublej.jpg")
    (abc-radio-australia
     :name "ABC Radio Australia" :carrier abc :id "ramulti"
     :key "RA_ML" :l2 "2109446/ramulti/master.m3u8"
     :api radio-f--abc-station-api-url :processor radio-f--abc-processor)
    (abc-kids
     :name "ABC Kids Listen" :carrier abc :id "abckids" :city "Sydney"
     :key "KIDSLISTEN" :track-key "KIDSLISTEN"
     :l2 "20001634/abckidsnsw/master.m3u8"
     :api radio-f--abc-track-api-url :processor radio-f--abc-track-processor
     :visual "assets/abc/abc-kids-listen.jpg"))
  "Input data used by the URL templates to retrieve metadata, stream types, and web
links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--abc-station-api-url
  "https://www.abc.net.au/core-next/api/epgNowPlaying/<<key>>/now?imageRatio=1x1"
  "Recipe used to retrieve JSON program data from the ABC.")

(defconst radio-f--abc-track-api-url
  "https://www.abc.net.au/core-next/api/musicNowPlaying/<<track-key>>/?tz=Australia/<<city>>"
  "Recipie to retrieve JSON track data from the ABC.")


;; == WEB URL ==========

(defconst radio-f--abc-www-url
  "https://www.abc.net.au/listen/live/<<id>>"
  "URL template for ABC station home pages.")


;; == STREAM URLS =======

;; Redirects to the Level Two stream.
(defconst radio-f--abc-stream-level-one
  "https://streaming.abc-cdn.net.au/audio/hls/<<id>>.m3u8?source=web"
  "Template for ABC Level One audio stream playback.")

;; This is the actual URL for the Level One stream.
;; Listed here for redundancy if the URL for the Level One stream
;; is down.
(defconst radio-f--abc-stream-level-two
  "https://mediaserviceslive.akamaized.net/hls/live/<<l2>>"
  "Template for ABC Level Two audio stream playback.")


;; == STREAM LEVELS =====

(defconst radio-f--abc-streams
  `((One     . ,radio-f--abc-stream-level-one)
    (Two     . ,radio-f--abc-stream-level-two)
    (Default . ,radio-f--abc-stream-level-one))
  "Audio stream templates provided by the ABC.")

(defun radio-f--set-abc-api-url ()
  (let* ((station (radio-f--get-current-station-data))
         (api (plist-get station :api)))
    (setq radio-f--abc-api-url
          (symbol-value api))))



;; == PROCESSORS ================================

(defun radio-f--abc-processor (data station)
  (let* ((name (plist-get station :name))
         (processor (plist-get station :processor))
         (image (cdr (assoc "preparedImage" data)))
         (prepared (cdr (assoc "preparedPresenters" data)))
         (presenters (aref prepared 0))
         (p-names (cdr (assoc "names" presenters)))
         (src (cdr (assoc "srcSet" image)))
         (img (aref src 3))
         (artist (cdr (assoc "title" data)))
         (title (cdr (assoc "full" p-names)))
         (start (cdr (assoc "start" data)))
         (end (cdr (assoc "end" data)))
         (image-url
          (string-remove-suffix " 580w" img))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,image-url))))

(defun radio-f--abc-track-processor (data station)
  (let* ((name (plist-get station :name))
         (processor (plist-get station :processor))
         (info (cdr (assoc "mapiNow" data)))
         (artist (cdr (assoc "artist" info)))
         (title (cdr (assoc "title" info)))
         (start (cdr (assoc "lastUpdated" data)))
         (end (cdr (assoc "nextUpdated" data)))
         (image-url (cdr (assoc "primaryImage" info)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,image-url))))

(defun radio-f--abc-news-processor (data station)
  (let* ((name (plist-get station :name))
         (processor (plist-get station :processor))
         (image (cdr (assoc "preparedImage" data)))
         (src (cdr (assoc "srcSet" image)))
         (img (aref src 3))
         (title (cdr (assoc "title" data)))
         (start (cdr (assoc "start" data)))
         (end (cdr (assoc "end" data)))
         (image-url
          (string-remove-suffix " 580w" img))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" img title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,name)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,image-url))))


(provide 'radio-f-abc)

;;; radio-f-abc.el ends here
