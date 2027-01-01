;;; radio-f-hr.el --- HR plugin for Radio F -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Created: Wed 30 Sep 26
;; Keywords: hypermedia, network, streaming, radio, Germany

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
;; Hessischer Rundfunk carrier for Radio F: 18 Stations.
;;
;; Uses the ARD Audiothek API for JSON.


;;; Code:

;; == STATION PLIST =====

(defconst radio-f--hr-carrier
  '(:native "Hessischer Rundfunk"
    :carrier hr
    :api radio-f--hr-api-url
    :l1-stream radio-f--hr-l1-stream
    :l2-stream radio-f--hr-l2-stream
    :processor radio-f--hr-processor
    :www radio-f--hr-www-url
    :timer 30)
  "Main metadata for the HR carrier.")

(defconst radio-f--hr-stations
  '((hr1-rhein-main
     :name "HR 1 Rhein-Main" :station "hr1"
     :id "hr1rm" :l2-id "rheinmain" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "02c8711701430a34")
    (hr1-south-hessen
     :name "HR 1 Südhessen" :station "hr1"
     :id "hr1sh" :l2-id "suedhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "ec03b7c77866742c")
    (hr1-east-hessen
     :name "HR 1 Osthessen" :station "hr1"
     :id "hr1oh" :l2-id "osthessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "a7b5fc4a7ee0e948")
    (hr1-north-hessen
     :name "HR 1 Nordhessen" :station "hr1"
     :id "hr1nh" :l2-id "nordhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "fbbbdf64f82006c1")
    (hr1-middle-hessen
     :name "HR 1 Mittelhessen" :station "hr1"
     :id "hr1mh" :l2-id "mittelhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "2675995635e59225")
    (hr2-kultur
     :name "HR 2 Kultur" :station "hr2"
     :id "hr2" :l2-id "live" :bitrate "medium"
     :publisher "bb3ac9eaa762650d" :livestream "b137ee415c3a5dbc")
    (hr3-rhein-main
     :name "HR 3 Rhein-Main" :station "hr3"
      :id "hr3rm" :id "rheinmain" :bitrate "high"
      :publisher "bb3ac9eaa762650d" :livestream "1e32c42a0fb482b5")
    (hr3-south-hessen
     :name "HR 3 Südhessen" :station "hr3"
     :id "hr3sh" :l2-id "suedhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "cc89ca8be6e1e4bd")
    (hr3-east-hessen
     :name "HR 3 Osthessen" :station "hr3"
     :id "hr3eh" :l2-id "osthessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "c56beac1f68791c3")
    (hr3-north-hessen
     :name "HR 3 Nordhessen" :station "hr3"
     :id "hr3nh" :l2-id "nordhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "848503a0d4395b3b")
    (hr3-middle-hessen
     :name "HR 3 Mittelhessen" :station "hr3"
     :id "hr3mh" :l2-id "mittelhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "933d6b03547f29d6")
    (hr4-rhein-main
     :name "HR 4 Rhein-Main" :station "hr4"
     :id "hr4rm" :id "rheinmain" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "943831064f22c43f")
    (hr4-south-hessen
     :name "HR 4 Südhessen" :station "hr4"
     :id "hr4sh" :l2-id "suedhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "2de1602d36586125")
    (hr4-east-hessen
     :name "HR 4 Osthessen" :station "hr4"
     :id "hr4eh" :l2-id "osthessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "5f5a02ee84420daa")
    (hr4-north-hessen
     :name "HR 4 Nordhessen" :station "hr4"
     :id "hr4nh" :l2-id "nordhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "009bd9c1603de6ac")
    (hr4-middle-hessen
     :name "HR 4 Mittelhessen" :station "hr4"
     :id "hr4mh" :l2-id "mittelhessen" :bitrate "high"
     :publisher "bb3ac9eaa762650d" :livestream "d336a659fb7aa289")
    (hr-info
     :name "HR iNFO" :station "hrinfo"
     :id "hrinfo" :l2-id "live" :bitrate "high"
     :publisher "32a2d9c329891a0b" :livestream "3234916d9fbf2a76")
    ;;
    ;; This station is why I decided to add ARD carriers. You FM is famous
    ;; in Europe for the Saturday night techno/EDM program "World Club
    ;; Dome."  It's so popular that there's a World Club Dome Festival
    ;; held in Frankfut, which is attended by over 120,000 ravers every June.
    ;;
    (hr-dasding
     :name "DASDING (You FM)" :station "dasding"
     :id "dasding" :l2-id "mp3" :bitrate "128"
     :publisher "32a2d9c329891a0b" :livestream "a881787b1fcc4085"
     :l2-stream radio-f--dasding-level-two))
  "Station-specific metadata for HR stations.")


;; == API URLS ==========

(defconst radio-f--hr-radio-api-url
  "https://programm-api.ard.de/radio/api/channel/urn:ard:permanent-livestream:<<livestream>>?pastHours=0.1"
  "Template to retrieve metadata from all supported carriers through
the ARD Audiothek API.")

(defconst radio-f--hr-api-url
  "https://api.ardaudiothek.de/graphql?query=query%20MediaCollectionPermanentLivestreamsQuery(%24id%3AString!)%7BpermanentLivestream(id%3A%24id)%7BmediaCollection(v%3AV6A)%7D%7D&variables=%7B%22id%22%3A%22urn%3Aard%3Apermanent-livestream%3A<<livestream>>%22%7D"
  "Template to retrieve metadata for HR web streams.")

(defconst radio-f--hr-www-url
  "https://www1.hr.de/radio/<<ard-id>>/index.html"
  "URL template for HR station home pages.")


;; == STREAM URLS =======

(defconst radio-f--hr-l1-stream ;; AAC, 192kbps
  "https://hr-radio.ard-mcdn.de/hr/radio/<<id>>/hls/master.m3u8"
  "Template for HR Level One audio stream playback.")

(defconst radio-f--hr-l2-stream ;; MP3
  "https://dispatcher.rndfnk.com/hr/<<station>>/<<l2-id>>/<<bitrate>>"
  "Template for HR Level Two audio stream playback.")

(defconst radio-f--dasding-l2-stream
  "https://dispatcher.rndfnk.com/hr/<<station>>/<<l2-id>>/mp3/<<bitrate>>/stream.mp3"
  "Template for HR DASDING Level Two audio stream playback.")


;; == PROCESSORS ================================

(defun radio-f--hr-processor (data station)
  "Process HR Web DATA for STATION."
  (let* ((name (plist-get station :name))
         (root (cdr (assoc "data" data)))
         (stream (cdr (assoc "permanentLivestream" root)))
         (media (cdr (assoc "mediaCollection" stream)))
         (meta (cdr (assoc "meta" media)))
         (images (cdr (assoc "images" meta)))
         (now (aref images 1))
         (artist (cdr (assoc "title" meta)))
         (title (cdr (assoc "clipSourceName" meta)))
         (start (floor (float-time)))
         (end (floor (float-time)))
         (visual-url (cdr (assoc "url" now)))
         (item-id (secure-hash
                   'sha3-224
                   (format "%s|%s" artist title))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,visual-url))))

;; As always, this processor keeps breaking; ARD can't seem to
;; decide to place new tracks on the top of the list or the bottom.
;; If the former, it works; if the latter, new track info never
;; transistions.

(defun radio-f--hr-radio-processor (data station)
  (let* ((name (plist-get station :name))
         (events (cdr (assoc "events" data)))
         (events (aref events 0))
         (clips (cdr (assoc "clips" events)))
         (now (aref clips 0))
         (image  (cdr (assoc "image" now)))
         (artist (cdr (assoc "artist" now)))
         (title (cdr (assoc "title" now)))
         (start
          (time-convert
           (date-to-time
            (cdr (assoc "start" now)))
           'integer))
         (end
          (time-convert
           (date-to-time
            (cdr (assoc "end" now)))
           'integer))
         (visual-url (cdr (assoc "url" image)))
         (item-id
          (secure-hash
           'sha3-224
           (format "%s|%s|%s|%s" artist title start end))))
    `((name       . ,name)
      (item-id    . ,item-id)
      (artist     . ,artist)
      (title      . ,title)
      (start      . ,start)
      (end        . ,end)
      (visual-url . ,visual-url))))

(provide 'radio-f-hr)

;;; radio-f-hr.el ends here
