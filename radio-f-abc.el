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
;; ABC (Australia) Plugin for Radio F. 53


;;; Code:
;;
;; The JSON for ABC includes a key `isAustralian'.  As an American, I can
;; appreciate the patriotism.

;; https://www.abc.net.au/core-next/api/musicNowPlaying/H100

;; LOCAL STATIONS
;; 702 ABC Sydney
;; https://streaming.abc-cdn.net.au/audio/hls/localsydney.m3u8?source=web
;; https://www.abc.net.au/core-next/api/epgNowPlaying/LOCAL_SYDNEY/now?imageRatio=1x1
;; Broken Hill
;; https://streaming.abc-cdn.net.au/audio/hls/localbrokenhill.m3u8?source=web
;; https://www.abc.net.au/core-next/api/epgNowPlaying/LOCAL_BROKENHILL/now?imageRatio=1x1
;; https://live-radio01.mediahubaustralia.com/5BRHW/aac/?source=web
;; Central Coast
;; https://streaming.abc-cdn.net.au/audio/hls/localcentralcoast.m3u8?source=web
;; https://www.abc.net.au/core-next/api/epgNowPlaying/LOCAL_CENTRALCOAST/now?imageRatio=1x1
;;
;; Central West
;; Coffs Coast
;; Illawarra
;; Mid North Coast
;; New England North West
;; Newcastle
;; North Coast
;; Riverina
;; South East NSW
;; Upper Hunter
;; Western Plains
;; Canberra, Queanbeyan, Yass
;; Darwin, Katherine, Palmerston
;; Alice Springs
;; Katherine
;; 774 ABC Melbourne
;; 774 ABC Melbourne
;; Ballarat
;; Central Victoria
;; Gippsland
;; Goulburn Murray
;; Mildura-Swan Hill
;; Shepparton
;; South West Victoria
;; Wimmera
;; Adelaide
;; Eyre Peninsula
;; North and West
;; Riverland
;; South East
;; 936 ABC Hobart
;; Northern Tasmania
;; 612 ABC Brisbane
;; Capricornia
;; Far North
;; Gold Coast
;; North Queensland
;; North West Queensland
;; Southern Queensland
;; Sunshine Coast
;; Tropical North
;; Western Queensland
;; Wide Bay
;; 102.5 ABC Perth
;; Esperance
;; Goldfields
;; Great Southern
;; Kimberley
;; Midwest & Wheatbelt
;; Pilbara
;; South West

;; ABC NewsRadio
;; ABC Sport
;; ABC Kids listen
;; ABC Radio Australia
;; Radio Australia
;; ABC Classic FM
;; https://abc.streamguys1.com/live/classicfmnsw/icecast.audio
;; ABC triple j
;; Double J
;; ABC Country
;; ABC Jazz
;; triple j Unearthed
;; ABC WBBL
;; ABC AFLW
;; ABC SPORT EXTRA
;; ABC Classic 2
;; triple j Hottest



;; == STATION PLIST =====

(defconst radio-f--abc-stations
  '((abc-sydney
     :name "ABC Sydney" :carrier abc :id "sydney"
     :key "LOCAL_SYDNEY" :l2 "2038302/localsydney/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-broken-hill
     :name "ABC Broken Hill" :carrier abc :id "brokenhill"
     :key "LOCAL_BROKENHILL" :l2 "2038262/localbrokenhill/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-central-coast
     :name "ABC Central Coast" :carrier abc :id "centralcoast"
     :key "LOCAL_CENTRALCOAST" :l2 "2038258/localcentralcoast/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-central-west
     :name "ABC Central West" :carrier abc :id "centralwest"
     :key "LOCAL_CENTRALWEST":l2 "2038243/localcentralwest/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-coffs-coast
     :name "ABC Coffs Coast" :carrier abc :id "coffscoast"
     :key "LOCAL_COFFSCOAST" :l2 "2038246/localcoffscoast/index.m3u8"
     :processor radio-f--abc-processor)
    (abc-illawarra
     :name "ABC Illawarra" :carrier abc :id "illawarra"
     :key "LOCAL_ILLAWARRA" :l2 "2038245/localillawarra/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-mid-north-coast
     :name "ABC Mid North Coast" :carrier abc :id "midnorthcoast"
     :key "LOCAL_MIDNORTHCOAST" :l2 "2038264/localmidnorthcoast/index.m3u8"
     :processor radio-f--abc-processor)
    (abc-new-england-north-west
     :name "ABC New England North West" :carrier abc :id "newenglandnorthwest"
     :key "LOCAL_NEWENGLANDNORTHWEST" :l2 "2038242/localnewengland/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-newcastle
     :name "ABC Newcastle" :carrier abc :id "newcastle"
     :key "LOCAL_NESCASTLE" :l2 "2038306/localnewcastle/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-north-coast
     :name "ABC Nort Coast" :carrier abc :id "northcoast"
     :key "LOCAL_NORTHCOAST" :l2 "2038170/localnorthcoast/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-riverina
     :name "ABC Riverina" :carrier abc :id "riverina"
     :key "LOCAL_RIVERINA" :l2 "2038241/localriverina/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-southeastnsw
     :name "ABC South East NSW" :carrier abc :id "southeastnsw"
     :key "LOCAL_SOUTHEASTNSW" :l2 "2038247/localsoutheastnsw/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-upper-hunter
     :name "ABC Upper Hunter" :carrier abc :id "upperhunter"
     :key "LOCAL_UPPERHUNTER" :l2 "2106353/localmuswellbrook/index.m3u8"
     :processor radio-f--abc-processor)
    (abc-western-plains
     :name "ABC Western Plains" :carrier abc :id "westernplains"
     :key "LOCAL_WESTERNPLAINS" :l2 "2038336/localdubbo/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-canberra
     :name "ABC Canberra" :carrier abc :id "canberra"
     :key "LOCAL_CANBERRA" :l2 "2038303/localcanberra/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-darwin
     :name "ABC Darwin" :carrier abc :id "darwin"
     :key "LOCAL_DARWIN" :l2 "2038307/localdarwin/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-alice-springs
     :name "ABC Alice Springs" :carrier abc :id "alicesprings"
     :key "LOCAL_ALICESPRINGS" :l2 "2038339/localalicesprings/master.m3u8"
     :processor radio-f--abc-processor)
    ;; ABC Katherine is not streamed. Broadcasts include the Outback Rural
    ;; Report at 6:15am CST and this can be heard on the stream from Alice
    ;; Springs. All other programs are streamed via ABC Darwin.
    (abc-ballarat
     :name "ABC Ballarat" :carrier abc :id "ballarat"
     :key "LOCAL_BALLARAT" :l2 "2038263/localballarat/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-central-victoria
     :name "ABC Central Victoria" :carrier abc :id "centralvictoria"
     :key "LOCAL_CENTRALVICTORIA" :l2 "2038259/localcentralvic/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-gippsland
     :name "ABC Gippsland" :carrier abc :id "gippsland"
     :key "LOCAL_GIPPSLAND" :l2 "2038324/localsale/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-goulburn-murray
     :name "ABC Goulburn Murray" :carrier abc :id "goulburnmurray"
     :key "LOCAL_GOULBURNMURRAY" :l2 "2038326/localwodonga/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-mildura-swan-hil
     :name "ABC Mildura-Swan Hill" :carrier abc :id "milduraswanhill"
     :key "LOCAL_MILDURASWANHILL" :l2 "2038265/localmilduraswanhill/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-shepparton
     :name "ABC Shepparton" :carrier abc :id "shepparton"
     :key "LOCAL_SHEPPARTON" :l2 "2038249/localshepparton/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-south-west-victoria
     :name "ABC South-West Victoria" :carrier abc :id "southwestvictoria"
     :key "LOCAL_SOUTHWESTVICTORIA" :l2 "2038261/localwesternvic/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-wimmera
     :name "ABC Wimmera" :carrier abc :id "wimmera"
     :key "LOCAL_WIMMERA" :l2 "2038261/localwesternvic/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-adelaide
     :name "ABC Adelaide" :carrier abc :id "adelaide"
     :key "LOCAL_ADELAIDE" :l2 "2038298/localadelaide/index.m3u8"
     :processor radio-f--abc-processor)
    (abc-eyre-peninsula
     :name "ABC Eyre Peninsula" :carrier abc :id "eyre"
     :key "LOCAL_EYRE" :l2 "2038152/localeyre/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-north-and-west
     :name "ABC North and West" :carrier abc :id "northandwest"
     :key "LOCAL_NORTHANDWEST" :l2 "2038329/localportpirie/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-riverland
     :name "ABC Riverland" :carrier abc :id "riverland"
     :key "LOCAL_RIVERLAND" :l2 "2038160/localriverland/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-south-east
     :name "ABC South East" :carrier abc :id "southeast"
     :key "LOCAL_SOUTHEAST" :l2 "2038155/localsoutheastsa/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-hobart
     :name "ABC Hobart" :carrier abc :id "hobart"
     :key "LOCAL_HOBART" :l2 "2038268/localhobart/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-norhtern-tasmania
     :name "ABC Northern Tasmania" :carrier abc :id "northerntasmania"
     :key "LOCAL_NORTHERNTASMANIA" :l2 "2038356/locallaunceston/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-brisbane
     :name "ABC Brisbane" :carrier abc :id "brisbane"
     :key "LOCAL_BRISBANE" :l2 "2038304/localbrisbane/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-capricornia
     :name "ABC Capricornia" :carrier abc :id "capricornia"
     :key "LOCAL_CAPRICORNIA" :l2 "2038251/localcapricornia/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-far-north
     :name "ABC Far North" :carrier abc :id "farnorth"
     :key "LOCAL_FARNORTH" :l2 "2038337/localcairns/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-gold-coast
     :name "ABC Gold Coast" :carrier abc :id "goldcoast"
     :key "LOCAL_GOLDCOAST" :l2 "2038269/localgoldcoast/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-north-queensland
     :name "ABC North Queensland" :carrier abc :id "northqld"
     :key "LOCAL_NORTHQLD" :l2 "2038157/localnorthqld/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-north-west-queensland
     :name "ABC North Queensland" :carrier abc :id "northwestqld"
     :key "LOCAL_NORTHWESTQLD" :l2 "2038331/locallongreach/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-southern-queensland
     :name "ABC Soutern Queensland" :carrier abc :id "southernqld"
     :key "LOCAL_SOUTHERNQLD" :l2 "2038328/localtoowoomba/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-sunshine-coast
     :name "ABC Sunshine Coast" :carrier abc :id "sunshinecoast"
     :key "LOCAL_SUNSHINECOAST" :l2 "2038156/localsunshine/index.m3u8"
     :processor radio-f--abc-processor)
    (abc-tropical-north
     :name "ABC Tropical North" :carrier abc :id "tropicalnorth"
     :key "LOCAL_TROPICALNORTH" :l2 "2038171/localtropic/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-western-queensland
     :name "ABC Western Queensland" :carrier abc :id "westernqld"
     :key "LOCAL_WESTERNQLD" :l2 "2038331/locallongreach/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-wide-bay
     :name "ABC Wide Bay" :carrier abc :id "widebay"
     :key "LOCAL_WIDEBAY" :l2 "2038240/localwidebay/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-perth
     :name "ABC Perth" :carrier abc :id "perth"
     :key "LOCAL_PERTH" :l2 "2038301/localperth/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-esperance
     :name "ABC Esperance" :carrier abc :id "esperance"
     :key "LOCAL_ESPERANCE" :l2 "2038257/localesperance/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-goldfields
     :name "ABC Goldfields" :carrier abc :id "goldfields"
     :key "LOCAL_GOLDFIELDS" :l2 "2038335/localkalgoorlie/masterhq.m3u8"
     :processor radio-f--abc-processor)
    (abc-great-southern
     :name "ABC Great Southern" :carrier abc :id "greatsouthern"
     :key "LOCAL_GREATSOUTHERN" :l2 "2038250/localgreatsouthern/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-kimberly
     :name "ABC Kimberly" :carrier abc :id "kimberly"
     :key "LOCAL_KIMBERLY" :l2 "2038325/localbroome/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-midwest-and-wheatbelt
     :name "ABC Midwest & Wheatbelt" :carrier abc :id "midwestwheatbelt"
     :key "LOCAL_MIDWESTWHEATBELT" :l2 "2038256/localwheatbelt/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-pilbara
     :name "ABC Pilbara" :carrier abc :id "pilbara"
     :key "LOCAL_PILBARA" :l2 "2038334/localkarratha/master.m3u8"
     :processor radio-f--abc-processor)
    (abc-south-west
     :name "ABC South West" :carrier abc :id "southwestwa"
     :key "LOCAL_SOUTHWESTWA" :l2 "localbunbury/master.m3u8"
     :processor radio-f--abc-processor))
    "Input data used by the URL templates to retrieve metadata, stream types, and web
links for the presentation views.")


;; == API URLS ==========

(defconst radio-f--abc-api-url
  "https://www.abc.net.au/core-next/api/epgNowPlaying/<<key>>/now?imageRatio=1x1"
  "Recipe used to retrieve JSON program data from the ABC.")

(defconst radio-f--abc-track-api-url
  "https://rms.api.abc.co.uk/v2/services/<<id>>/segments/latest?limit=5"
    "Recipe used to retrieve JSON track data from the ABC.")


;; == WEB URL ==========

(defconst radio-f--abc-www-url
  "https://www.abc.net.au/listen/live/<<id>>"
  "URL template for ABC station home pages.")


;; == STREAM URLS =======

(defconst radio-f--abc-stream-level-one
  "https://streaming.abc-cdn.net.au/audio/hls/local<<id>>.m3u8?source=web"
  "Template for Yle Level One audio stream playback.")

(defconst radio-f--abc-stream-level-two
  "https://mediaserviceslive.akamaized.net/hls/live/<<l2>>"
  "Template for Yle Level Two audio stream playback.")


;; == STREAM LEVELS =====

(defconst radio-f--abc-streams
  `((One     . ,radio-f--abc-stream-level-one)
    (Two     . ,radio-f--abc-stream-level-two)
    (Default . ,radio-f--abc-stream-level-one))
  "Audio stream templates provided by the ABC.")


;; == PROCESSORS ================================

(defun radio-f--abc-processor (data station)
  (let* ((name (plist-get station :name))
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

(provide 'radio-f-abc)

;;; radio-f-abc.el ends here
