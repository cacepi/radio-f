;;; radio-f-rc.el --- RADIO-CANADA plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Wed 30 Dec 26
;; Localewords: hypermedia, network, streaming, radio, Canadiens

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
;; Radio Canada plugin for Radio F: 46 stations.
;;
;; The following countries are region locked to Canada, so I can't retrieve their
;; stream URLs:
;;
;; Hip-Hop
;; Atmosphère
;; Rock
;; Musique Les Fêtes



;;; Code:

;; == STATION PLIST =====

(defconst radio-f--rc-carrier
  '(:native "Radio Canada"
    :carrier rc
    :api nil
    :l1-stream radio-f--rc-l1-stream
    :www radio-f--rc-www-url
    :processor radio-f--rc-processor
    :timer 20)
  "Carrier metadata for the RC.")

(defconst radio-f--rc-stations
  '((ici-abitibi-temiscamingue
     :name "ICI Première Abitibi-Témiscamingue" :id "2006955"
     :tag "P-2QROU0_ROU"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-alberta
     :name "ICI Première Alberta" :id "2006949"
     :tag "P-2AEDM0_EDM" :l2-tag "CBK1FM_RC" :locale "13"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-bas-saint-laurent
     :name "ICI Première Bas-Saint-Laurent" :id "2006651"
     :tag "P-2QRIM0_RIM" :l2-tag "CBK1FM_RC" :locale "20"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-colombie-brittanique
     :name "ICI Première Colombie-Brittanique" :id "2006975"
     :tag "P-2BVAN0_VAN"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-cote-nord
     :name "ICI Première Côte-Nord" :id "2041052"
     :tag "P-2QSEP0_SEP"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-estrie
     :name "ICI Première Estrie" :id "2006971"
     :tag "P-2QSHE0_SHE"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-gaspesie–iles-madeleine
     :name "ICI Première Gaspésie–Îles-de-la-Madeleine" :id "2006951"
     :tag "P-2QMAT0_MAT"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-grand-nord
     :name "ICI Première Grand Nord" :id "2006975"
     :tag "P-2BVAN0_VAN"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-ile-prince-edouard
     :name "ICI Première Île-du-Prince-Édouard" :id "2006948"
     :tag "P-2EMCT3_CHR"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-mauricie–centre-quebec
     :name "ICI Première Mauricie–Centre-du-Québec" :id "2006974"
     :tag "P-2QTRV0_TRV"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-manitoba
     :name "ICI Première Manitoba" :id "2006977"
     :tag "P-2MWIN0_WIN"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-montreal
     :name "ICI Première Montréal" :id "2006635"
     :tag "P-2QMTL0_MTL"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-nord-ontario
     :name "ICI Première Nord de l'Ontario" :id "2006972"
     :tag "P-2OSUB0_SUB"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-nouveau-brunswick
     :name "ICI Première Nouveau-Brunswick" :id "2006952"
     :tag "P-2EMCT0_MCT"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-nouvelle-ecosse
     :name "ICI Première Nouvelle-Écosse" :id "2006950"
     :tag "P-2EMCT2_HAL"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-ottawa-gatineau
     :name "ICI Première Ottawa-Gatineau" :id "2006652"
     :tag "P-2OOTT0_OTT"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-quebec
     :name "ICI Première Québec" :id "2006953"
     :tag "P-2QQUE0_QUE"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-saguenay–lac-saint-jean
     :name "ICI Première Saguenay–Lac-Saint-Jean" :id "2006969"
     :tag "P-2QSAG0_SAG"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-saskatchewan
     :name "ICI Première Saskatchewan" :id "2006954"
     :tag "P-2SREG0_REG"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-terre-neuve-et-labrador
     :name "ICI Première Terre-Neuve-et-Labrador" :id "2006950"
     :tag "P-2EMCT2_HAL"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-toronto
     :name "ICI Première Toronto" :id "2006973"
     :tag "P-2OTOR0_TOR"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (ici-windsor
     :name "ICI Première Windsor" :id "2006976"
     :tag "P-2OWDR0_WDR"
     :web "premiere"
     :visual "assets/rc/rc-ici-premiere.webp")
    (musique-a-t
     :name "ICI Musique Abitibi-Témiscamingue" :id "2006986"
     :tag "M-1OOTT0_OTT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-alberta
     :name "ICI Musique Alberta" :id "2006999"
     :tag "M-7AEDM0_EDM"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-b-s-l
     :name "ICI Musique Bas-Saint-Laurent" :id "2006987"
     :tag "M-7QRIM0_RIM"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-c-b
     :name "ICI Musique Colombie-Brittanique" :id "2006996"
     :tag "M-7BVAN0_VAN"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-c-n
     :name "ICI Musique Côte-Nord" :id "2006987"
     :tag "M-7QRIM0_RIM"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-estrie
     :name "ICI Musique Estrie" :id "2006989"
     :tag "M-7QSHE0_SHE"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-g–i-m
     :name "ICI Musique Gaspésie–Îles-de-la-Madeleine" :id "2006987"
     :tag "M-7QRIM0_RIM"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-g-n
     :name "ICI Musique Grand Nord" :id "2006996"
     :tag "M-7BVAN0_VAN"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-i-p-e
     :name "ICI Musique Île-du-Prince-Édouard" :id "2006980"
     :tag "M-7EMCT0_MCT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-m–c-q
     :name "ICI Musique Mauricie–Centre-du-Québec" :id "2006998"
     :tag "M-7MWIN0_WIN"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-manitoba
     :name "ICI Musique Manitoba" :id "2006992"
     :tag "M-7QTRV0_TRV"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-montreal
     :name "ICI Musique Montréal" :id "2006979"
     :tag "M-7QMTL0_MTL"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-nord-ontario
     :name "ICI Musique Nord de l'Ontario" :id "2006990"
     :tag "M-7OSUB0_SUB"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-nouveau-brunswick
     :name "ICI Musique Nouveau-Brunswick" :id "2006980"
     :tag "M-7EMCT0_MCT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-nouvelle-ecosse
     :name "ICI Musique Nouvelle-Écosse" :id "2006980"
     :tag "M-7EMCT0_MCT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-ottawa-gatineau
     :name "ICI Musique Ottawa-Gatineau" :id "2006986"
     :tag "M-7OOTT0_OTT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-quebec
     :name "ICI Musique Québec" :id "2006950"
     :tag "M-7QQUE0_QUE"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-saguenay–lac-saint-jean
     :name "ICI Musique Saguenay–Lac-Saint-Jean" :id "2006988"
     :tag "M-7QSAG0_SAG"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-saskatchewan
     :name "ICI Musique Saskatchewan" :id "2022748"
     :tag "M-7SREG0_REG"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-terre-neuve-et-labrador
     :name "ICI Musique Terre-Neuve-et-Labrador" :id "2006980"
     :tag "M-7EMCT0_MCT"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-toronto
     :name "ICI Musique Toronto" :id "2006979"
     :tag "M-7QMTL0_MTL"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-windsor
     :name "ICI Musique Windsor" :id "2006979"
     :tag "M-7QMTL0_MTL"
     :web "musique"
     :visual "assets/rc/rc-ici-musique.webp")
    (musique-classique
     :name "ICI Musique Classique" :id "2007000"
     :tag "MUSE"
     :web "musique-classique"
     :visual "assets/rc/rc-ici-premiere-blanc.webp")
    (rc-histoire
     :name "ICI Histoire" :id "2006974"
     :tag "P-RPHISTO_MTL"
     :web "histoire"
     :visual "assets/rc/rc-ici-premiere-blanc.webp"))
  "Station-specific metadata for the RC carrier.")


;; == WEB URL ==========

(defconst radio-f--rc-www-url
  "https://ici.radio-canada.ca/ohdio/<<web>>"
  "URL Template for RC station home pages.")


;; == API URLS ==========

(defconst radio-f--rc-api-url
  "https://services.radio-canada.ca/bff/audio/graphql?opname=liveSchedules&extensions={\"persistedQuery\":{\"version\":1,\"sha256Hash\":\"82ee968b8282fc3281e07c49d737358d1fb2ca7fea32b9c523d74155a1998327\"}}&variables={\"params\":{\"regionId\":1}}"
  "Template to retrieve metadata for RC Radio.")


;; == STREAM URLS =======

(defconst radio-f--rc-l1-stream
  "https://rcavliveaudio.akamaized.net/hls/live/<<id>>/<<tag>>/master.m3u8"
  "Template for RC Level One stream playback.")

;; https://services.radio-canada.ca/bff/audio/graphql?opname=liveSchedules&extensions={"persistedQuery":{"version":1,"sha256Hash":"82ee968b8282fc3281e07c49d737358d1fb2ca7fea32b9c523d74155a1998327"}}&variables={"params":{"regionId":1}}
;; "This operation has been blocked as a potential Cross-Site Request Forgery (CSRF). Please either specify a 'content-type' header (with a type that is not one of application/x-www-form-urlencoded, multipart/form-data, text/plain) or provide a non-empty value for one of the following headers: x-apollo-operation-name, apollo-require-preflight\n"


;; == PROCESSORS ================================

;; (defun radio-f--rc-processor (data station)
;;   "Process RC JSON DATA for STATION."
;;   (let* ((name (plist-get station :name))
;;          (data (cdr (assoc "data" data)))
;;          (now (aref data 0))
;;          (image (cdr (assoc "image" now)))
;;          (credits (cdr (assoc "title" now)))
;;          (artist (cdr (assoc "hostName" now)))
;;          (title (cdr (assoc "programTitle" now)))
;;          (start-time (cdr (assoc "epochStart" now)))
;;          (end-time (cdr (assoc "epochEnd" now)))
;;          (start (/ start-time 1000))
;;          (end (/ end-time 1000))
;;          (image (cdr (assoc "programImage" now)))
;;          (item-id (secure-hash
;;                    'sha3-224
;;                    (format "%s|%s|%s|%s" artist title start end))))
;;     `((name       . ,name)
;;       (item-id    . ,item-id)
;;       (artist     . ,artist)
;;       (title      . ,title)
;;       (start      . ,start)
;;       (end        . ,end)
;;       (visual-url
;;        . ,(and image
;;                (replace-regexp-in-string
;;                 "${width}" "600" image t t)
;;                (replace-regexp-in-string
;;                 "${ratio}" "1x1" image t t))))))

;; Interim Radio Canada processor until I can decipher proper
;; HTTP request headers for the GraphQL query.
;;
;; GraphQL: one more reason to hate Facebook.

(defun radio-f--rc-processor (data station)
  "Process RADIO-CANADA JSON DATA for STATION."
  (let* ((name (plist-get station :name))
         (timer (plist-get station :timer))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" name timer))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,name))))


(provide 'radio-f-rc)

;;; radio-f-rc.el ends here
