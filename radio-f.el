;;; radio-f.el --- A streaming library to access radio stations through Emacs -*- lexical-binding: t; -*-

;; Author: Jason Martens
;; URL: https://github.com/cacepi/radio-f
;; Version: 3.12.7
;; Package-Requires: ((emacs "30.1"))
;; Created: Thu 30 Jul 26
;; Keywords: hypermedia, network, streaming, radio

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
;; Radio F is a streaming library to access radio stations through Emacs.
;;
;; * Supports 600+ stations and live streams from France, Germany, Belgium,
;;   Austria, Estonia, Lithuania, Italy, Finland, Ireland, the United Kingdom,
;;   Australia, Finland, and more.
;; * Customizable information display, with artwork, track/program data,
;;   and selectable view style.
;; * Uses your choice of mpv, VLC, and EMMS as audio backends, with
;;   access to a selection of most commonly used controls: volume
;;   up/down, mute/unmute, pause, play, etc.
;;
;; See README.md for full documentation.


;;; Code:

(require 'json)
(require 'url)
(require 'seq)
(require 'emms nil t)
(require 'svg nil t)


;; == Custom ============

(defgroup radio-f nil
  "Radio F: a streaming library to access and play stations under
the Radio France banner."
  :group 'multimedia)

(defcustom radio-f-default-station "FIP"
  "The station to preferably play when launching Radio F.

Radio F determines available stations by examining the providers included
in `radio-f-carriers'.  If the preferred station is not available from
those carriers, the first station listed by the first carrier named in
`radio-f-carriers' is played instead."
  :type 'string
  :group 'radio-f)

(defcustom radio-f-view-style 'frame
  "View style for Radio F.

Window view displays the track information in a standard Emacs window.

Frame view displays the track information in a floating child frame,
locked to the frame of the calling parent.

Visibility of either view can be toggled with the function
`radio-f-toggle-view'."
  :type '(choice
          (const :tag "View track information in a child frame." frame)
          (const :tag "View track information in a window." window))
  :group 'radio-f)

(defcustom radio-f-player-program 'vlc
  "Audio backend used for Radio F playback.

The value may be one of:

  `emms'  Use EMMS for playback.
  `mpv'   Use mpv directly.
  `vlc'   Use VLC directly."
  :type '(choice
          (const :tag "EMMS" emms)
          (const :tag "mpv"  mpv)
          (const :tag "VLC"  vlc))
  :group 'radio-f)

(defcustom radio-f-favorite-stations nil
  "Stations to present as favorites for completion.

When nil, include all stations supplied by the carriers enabled in
`radio-f-carriers'."
  :type '(repeat string)
  :group 'radio-f)


;; == Custom Appearances ========================

(defgroup radio-f-appearance nil
  "Appearance settings for the Radio F presentation views."
  :group 'radio-f)

(defcustom radio-f-artwork-size 240
  "Set the pixel width and height of the artwork used in
the presentation views."
  :type 'integer
  :group 'radio-f-appearance)

(defcustom radio-f-show-track-info t
  "Show track info in the presentation views.  A non-nil value shows
track info; nil disables track info."
  :type '(choice
          (const :tag "Show Track Info" t)
          (const :tag "Don't Show Track Info" nil))
  :group 'radio-f-appearance)

(defcustom radio-f-show-station-name nil
  "Show station name among the track info in the presentation views.
A non-nil value shows the station name; nil disables station name."
  :type '(choice
          (const :tag "Show Station Name" t)
          (const :tag "Don't Show Station Name" nil))
  :group 'radio-f-appearance)

(defcustom radio-f-show-artwork t
  "Display artwork in the presentation views.  A non-nil value displays
the artwork; nil disables artwork."
  :type '(choice
          (const :tag "Show Track Info" t)
          (const :tag "Don't Show Track Info" nil))
  :group 'radio-f-appearance)

(defcustom radio-f-artwork-border-width 1
  "Width of the artwork border in pixels.  A value of zero disables
the border."
  :type 'integer
  :group 'radio-f-appearance)

(defcustom radio-f-artwork-radius 12
  "Radius of the corners, in pixels, of the track artwork.  A value of
zero disables the artwork radius."
  :type 'integer
  :group 'radio-f-appearance)

(defcustom radio-f-show-track-timeline nil
  "Display a track timeline in both presentation views, showing time
played and length for each track.  Non-nil values show the timeline;
nil disables it."
  :type 'boolean
  :group 'radio-f-appearance)


;; == Custom Audio settings =====================

(defgroup radio-f-audio nil
  "Audio settings for Radio F."
  :group 'radio-f)

(defcustom radio-f-default-volume 70
  "Set the default volume level for station playback.  The same volume
level is used for mpv and VLC.  This setting is not available in EMMS."
  :type 'integer
  :group 'radio-f-audio)

(defcustom radio-f-stream-level 'One
  "Choice of audio stream level.  Higher numbers represent increasingly
lower quality or bitrate."
  :type '(choice
          (const :tag "Level One: highest quality or bitrate stream available." One)
          (const :tag "Level Two: lower quality/bitrate than a Level One stream." Two)
          (const :tag "Level Three: even lower quality/bitrate." Three)
          (const :tag "Level Four: lowest quality/bitrate." Four))
  :group 'radio-f-audio)


;; == Custom Face settings  =====================

(defgroup radio-f-faces nil
  "Faces used by Radio F."
  :group 'radio-f)

(defface radio-f-regular
  '((t :inherit (variable-pitch) :weight regular :height 120))
  "Defines the underlying base face applied to the text in the Radio F
track info buffer.  This face is used in both frame and window view."
  :group 'radio-f-faces)

(defface radio-f-bold
  '((t :inherit (radio-f-regular) :weight bold))
  "Face used for the artist of the playing track.  This face is used
in both frame and window view."
  :group 'radio-f-faces)

(defface radio-f-timeline
  '((t :inherit (default) :weight medium :height 0.9))
  "Face used for the track timeline."
  :group 'radio-f-faces)


;; == Modes and mode control ============

;;;###autoload
(define-derived-mode radio-f-mode special-mode "Radio-F"
  "Major mode Radio F.

\\{radio-f-mode-map}"
  :keymap radio-f-mode-map
  :interactive nil
  (setq-local cursor-type nil)
  (setq-local left-margin-width 1)
  (setq-local right-margin-width 1)
  (setq-local truncate-lines nil)
  (setq-local word-wrap t)
  (setq-local radio-f-volume-change-amount 2)
  ;; Let the mouse wheel events control the volume level when
  ;; inside a view.
  (dolist (event '(wheel-up
                   double-wheel-up
                   triple-wheel-up))
    (define-key radio-f-mode-map
                (vector (list event))
                #'radio-f-volume-up))
  (dolist (event '(wheel-down
                   double-wheel-down
                   triple-wheel-down))
    (define-key radio-f-mode-map
                (vector (list event))
                #'radio-f-volume-down)))

(defvar-keymap radio-f-control-mode-map
  :doc "Global controls available while Radio F is running."
  "C-c f r"   #'radio-f
  "C-c f a"   #'radio-f-change-to-any-station
  "C-c f c"   #'radio-f-change-station
  "C-c f h"   #'radio-f-play-default-station
  "C-c f m"   #'radio-f-dark-mode
  "C-c f o"   #'radio-f-down
  "C-c f v"   #'radio-f-toggle-view
  "C-c f w"   #'radio-f-browse-station-page
  "C-c f ?"   #'radio-f-surprise-me
  "C-c f /"   #'radio-f-resize-window-view
  "<f7>"      #'radio-f-play-default-station
  "<f8>"      #'radio-f-pause-audio    ;; hit again to unpause
  "<f9>"      #'radio-f-change-station
  "<f10>"     #'radio-f-mute-audio     ;; hit again to unmute
  "<f11>"     #'radio-f-volume-down
  "<f12>"     #'radio-f-volume-up)

;;;###autoload
(define-minor-mode radio-f-control-mode
  "Provide global key bindings while Radio F is running."
  :global t
  :lighter " RadioF-Control"
  :keymap radio-f-control-mode-map
  :group 'radio-f)

;; Refer to commit 38af9286 for details
(defvar-keymap radio-f--pspm-override-map
  :doc "Empty map used to selectively disable Pixel-Scroll Precision Mode.")

(defun radio-f--disable-pspm ()
  "Disable the keymap for Pixel-Scroll Precision Mode in the current buffer
so its scrolling function, `pixel-scroll-precision', is never called.  Ever."
  (add-to-list
   'minor-mode-overriding-map-alist
   '(pixel-scroll-precision-mode
     . radio-f--pspm-override-map)))


;; == Variables for station/stream control ======

(defconst radio-f-carriers
  '(radio-france bbc rte sbfm br bremen dlr wdr rtbf hr mdr swr sr ndr rbb cbc err orf ruv rai yle lrt pbs abc rnz)
  "List of carriers that provide stations to Radio F.")

(defvar radio-f--current-station nil
  "Saves the identity of the currently playing station.")

(defvar radio-f--current-carrier nil
  "Saves the identity of the current station's carrier.")

(defvar radio-f--directory
  (if (null load-file-name)
      (expand-file-name default-directory)
    (file-name-directory
     (or load-file-name (buffer-file-name))))
    "Stores the full pathname for the Radio F package.")


;; == Metadata system ===

(defvar radio-f--player-process nil
  "Tracks external player process.")

(defvar radio-f--timer nil
  "Timer for the polling interval.")

(defvar radio-f--current-station-info nil
  "Accepted metadata for the current station.")

(defvar radio-f--current-track-info nil
  "Accepted metadata for the currently playing track.")

(defvar radio-f--current-item-id nil
  "Identifier for the currently accepted program or track.")

(defun radio-f--stations ()
  "Return stations supplied by enabled carriers."
  (apply #'append
         (mapcar
          (lambda (carrier)
            (pcase carrier
              ('bbc radio-f--bbc-stations)
              ('radio-france radio-f--radio-france-stations)
              ('rte radio-f--rte-stations)
              ('sbfm radio-f--sbfm-stations)
              ('br radio-f--br-stations)
              ('bremen radio-f--bremen-stations)
              ('dlr radio-f--dlr-stations)
              ('mdr radio-f--mdr-stations)
              ('ndr radio-f--ndr-stations)
              ('wdr radio-f--wdr-stations)
              ('hr radio-f--hr-stations)
              ('sr radio-f--sr-stations)
              ('swr radio-f--swr-stations)
              ('rbb radio-f--rbb-stations)
              ('rtbf radio-f--rtbf-stations)
              ('cbc radio-f--cbc-stations)
              ('err radio-f--err-stations)
              ('orf radio-f--orf-stations)
              ('ruv radio-f--ruv-stations)
              ('rai radio-f--rai-stations)
              ('yle radio-f--yle-stations)
              ('lrt radio-f--lrt-stations)
              ('pbs radio-f--pbs-stations)
              ('abc radio-f--abc-stations)
              ('rnz radio-f--rnz-stations)
              (_ nil)))
          radio-f-carriers)))

;; It's a surprise!
(defun radio-f--load-all-stations ()
  "Return all stations supported by Radio F."
  (radio-f--load-carriers)
  (append radio-f--bbc-stations
          radio-f--radio-france-stations
          radio-f--rte-stations
          radio-f--sbfm-stations
          radio-f--br-stations
          radio-f--bremen-stations
          radio-f--dlr-stations
          radio-f--wdr-stations
          radio-f--mdr-stations
          radio-f--ndr-stations
          radio-f--hr-stations
          radio-f--sr-stations
          radio-f--swr-stations
          radio-f--rbb-stations
          radio-f--rtbf-stations
          radio-f--cbc-stations
          radio-f--err-stations
          radio-f--orf-stations
          radio-f--ruv-stations
          radio-f--rai-stations
          radio-f--yle-stations
          radio-f--lrt-stations
          radio-f--pbs-stations
          radio-f--abc-stations
          radio-f--rnz-stations))

(defun radio-f--set-initial-station ()
  "Return the preferred station, or the first available station
from the first carrier defined in `radio-f-carriers'."
  (let ((stations
         (radio-f--all-station-names)))
    (if (member radio-f-default-station stations)
        radio-f-default-station
      (car stations))))

(defun radio-f--load-carriers ()
  "Load carrier modules, as defined in `radio-f-carriers'."
  (dolist (carrier radio-f-carriers)
    (pcase carrier
      ('bbc
       (require 'radio-f-bbc))
      ('radio-france
       (require 'radio-f-radio-france))
      ('rte
       (require 'radio-f-rte))
      ('sbfm
       (require 'radio-f-sbfm))
      ('br
       (require 'radio-f-br))
      ('bremen
       (require 'radio-f-bremen))
      ('dlr
       (require 'radio-f-dlr))
      ('mdr
       (require 'radio-f-mdr))
      ('ndr
       (require 'radio-f-ndr))
      ('wdr
       (require 'radio-f-wdr))
      ('hr
       (require 'radio-f-hr))
      ('sr
       (require 'radio-f-sr))
      ('swr
       (require 'radio-f-swr))
      ('rbb
       (require 'radio-f-rbb))
      ('rtbf
       (require 'radio-f-rtbf))
      ('cbc
       (require 'radio-f-cbc))
      ('err
       (require 'radio-f-err))
      ('orf
       (require 'radio-f-orf))
      ('ruv
       (require 'radio-f-ruv))
      ('rai
       (require 'radio-f-rai))
      ('yle
       (require 'radio-f-yle))
      ('lrt
       (require 'radio-f-lrt))
      ('pbs
       (require 'radio-f-pbs))
      ('abc
       (require 'radio-f-abc))
      ('rnz
       (require 'radio-f-rnz)))))

(defun radio-f--favorite-stations ()
  "Return the effective list of favorite stations."
  (or radio-f-favorite-stations
      (radio-f--all-station-names)))

(defun radio-f--get-current-station-data ()
  "Return the metadata plist for the current station."
  (cdr
   (seq-find
    (lambda (entry)
      (equal
       (plist-get (cdr entry) :name)
       radio-f--current-station))
    (radio-f--stations))))

(defun radio-f--get-station-page-template (carrier)
  "Return the station page URL template for CARRIER."
  (pcase carrier
    ('bbc
     radio-f--bbc-www-url)
    ('radio-france
     radio-f--radio-france-www-url)
    ('rte
     radio-f--rte-www-url)
    ('sbfm
     radio-f--sbfm-www-url)
    ('br
     radio-f--br-www-url)
    ('bremen
     radio-f--bremen-www-url)
    ('dlr
     radio-f--dlr-www-url)
    ('mdr
     radio-f--mdr-www-url)
    ('ndr
     radio-f--ndr-www-url)
    ('wdr
     radio-f--wdr-www-url)
    ('hr
     radio-f--hr-www-url)
    ('sr
     radio-f--sr-www-url)
    ('swr
     radio-f--swr-www-url)
    ('rbb
     radio-f--rbb-www-url)
    ('rtbf
     radio-f--rtbf-www-url)
    ('cbc
     radio-f--cbc-www-url)
    ('err
     radio-f--err-www-url)
    ('orf
     radio-f--orf-www-url)
    ('ruv
     radio-f--ruv-www-url)
    ('rai
     radio-f--rai-www-url)
    ('yle
     radio-f--yle-www-url)
    ('lrt
     radio-f--lrt-www-url)
    ('pbs
     radio-f--pbs-www-url)
    ('abc
     radio-f--abc-www-url)
    ('rnz
     radio-f--rnz-www-url)
    (_
     nil)))

(defun radio-f--get-stream-template (carrier)
  "Return the stream template for CARRIER."
  (let* ((streams
          (pcase carrier
            ('bbc radio-f--bbc-streams)
            ('radio-france radio-f--radio-france-streams)
            ('rte radio-f--rte-streams)
            ('sbfm radio-f--sbfm-streams)
            ('br radio-f--br-streams)
            ('bremen radio-f--bremen-streams)
            ('dlr radio-f--dlr-streams)
            ('mdr radio-f--mdr-streams)
            ('ndr radio-f--ndr-streams)
            ('wdr radio-f--wdr-streams)
            ('hr radio-f--hr-streams)
            ('sr radio-f--sr-streams)
            ('swr radio-f--swr-streams)
            ('rbb radio-f--rbb-streams)
            ('rtbf radio-f--rtbf-streams)
            ('cbc radio-f--cbc-streams)
            ('err radio-f--err-streams)
            ('orf radio-f--orf-streams)
            ('ruv radio-f--ruv-streams)
            ('rai radio-f--rai-streams)
            ('yle radio-f--yle-streams)
            ('lrt radio-f--lrt-streams)
            ('pbs radio-f--pbs-streams)
            ('abc radio-f--abc-streams)
            ('rnz radio-f--rnz-streams)))
         (level
          (or radio-f--session-stream-level
              radio-f-stream-level))
         (template (cdr (assq level streams)))
         (template
          (if (functionp template)
              (funcall template)
            template))
         (default (cdr (assq 'default streams))))
    (or template
        (if (functionp default)
            (funcall default)
          default))))

(defun radio-f--expand-url (template station)
  "Expand URL TEMPLATE using values from STATION."
  (let ((url template))
    (while (string-match "<<\\([^>]+\\)>>" url)
      (let* ((name (match-string 1 url))
             (key (intern (concat ":" name)))
             (value (plist-get station key)))
        (setq url
              (replace-match
               (or value "")
               t t url))))
    url))

(defun radio-f--get-stream-url ()
  "Return the streaming URL for the current station.

The URl is determined by examining the streams that a carrier has
available. If the user has specificed a stream type that the carrier
does not have, the stream returned is the highest level stream."
  (let* ((station
          (radio-f--get-current-station-data))
         (carrier
          (plist-get station :carrier))
         (template
          (radio-f--get-stream-template carrier)))
    (radio-f--expand-url template station)))

(defun radio-f--get-api-template (carrier)
  "Return the metadata URL template for CARRIER."
  (pcase carrier
    ('abc
     (radio-f--set-abc-api-url))
    ('bremen
     (radio-f--set-bremen-api-url))
    ('dlr
     (radio-f--set-dlr-api-url))
    ('hr
     (radio-f--set-hr-api-url))
    ('mdr
     (radio-f--set-mdr-api-url))
    ('ndr
     (radio-f--set-ndr-api-url))
    ('rbb
     (radio-f--set-rbb-api-url))
    ('rtbf
     (radio-f--set-rtbf-api-url))
    ('sr
     (radio-f--set-sr-api-url))
    ('swr
     (radio-f--set-swr-api-url))
    ('wdr
     (radio-f--set-wdr-api-url))
    ('yle
     (radio-f--set-yle-api-url))
    ('bbc radio-f--bbc-api-url)
    ('radio-france radio-f--radio-france-api-url)
    ('rte radio-f--rte-api-url)
    ('sbfm radio-f--sbfm-api-url)
    ('br radio-f--br-api-url)
    ('cbc radio-f--cbc-api-url)
    ('err radio-f--err-api-url)
    ('orf radio-f--orf-api-url)
    ('ruv radio-f--ruv-api-url)
    ('rai radio-f--rai-api-url)
    ('lrt radio-f--lrt-api-url)
    ('pbs radio-f--pbs-api-url)
    ('rnz radio-f--rnz-api-url)
    (_
     (error "Radio F: No metadata template for carrier %S"
            carrier))))


;; == Networking functions ======================

(defun radio-f--fetch-json ()
  "Fetch metadata JSON for the current station."
  (let* ((station (radio-f--get-current-station-data))
         (carrier (plist-get station :carrier))
         (template (radio-f--get-api-template carrier))
         (url (radio-f--expand-url template station))
         (url-request-extra-headers
          '(("Accept" . "application/json"))))
    ;; Testing.  Move along.
    ;; (message "Radio F metadata URL: %s" url)
    (url-retrieve
     url
     (lambda (status)
       (let ((retrieval-buffer (current-buffer))
             (error-data (plist-get status :error)))
         (unwind-protect
             (cond
              (error-data
               (message
                "Radio F: Metadata retrieval error: %S."
                error-data))
              ((not (progn
                      (goto-char (point-min))
                      (re-search-forward "\r?\n\r?\n" nil t)))
               (let ((message-log-max nil))
                 (message
                  "Radio F: Could not find end of HTTP headers.")))
              (t
               (let* ((raw-json
                       (buffer-substring-no-properties
                        (point)
                        (point-max)))
                      (decoded-json
                       (decode-coding-string raw-json 'utf-8)))
                 (radio-f--json-postmaster decoded-json))))
           (when (buffer-live-p retrieval-buffer)
             (kill-buffer retrieval-buffer)))))
     nil t t)))

(defun radio-f--json-postmaster (raw-json-string)
  "Parse RAW-JSON-STRING and process changed station metadata."
  (let* ((json-object-type 'alist)
         (json-array-type 'vector)
         (json-key-type 'string)
         (station (radio-f--get-current-station-data))
         ;; (_ (message "Radio F: station=%S content-type=%S"
         ;;    (car station)
         ;;    (plist-get station :raw)))
         (data
          (if (plist-get station :raw)
              raw-json-string
            (json-read-from-string raw-json-string)))
         (processor (plist-get station :processor))
         (track-info (funcall processor data station))
         (name (alist-get 'name track-info))
         (item-id (alist-get 'item-id track-info))
         (artist (alist-get 'artist track-info))
         (title (alist-get 'title track-info))
         (start (alist-get 'start track-info))
         (end (alist-get 'end track-info))
         (visual-url (alist-get 'visual-url track-info)))
    ;; Don't call the views if "item-id" hasn't changed.
    ;; Instead, Wait for a fetch to return fresh JSON.
    (unless (equal item-id radio-f--current-item-id)
      (setq radio-f--current-item-id item-id
            radio-f--current-track-info
            (cons `(fetch-time . ,(floor (float-time)))
                  track-info))
      (radio-f--record-track-log)
      ;; Direct callback to the Gatekeeper.
      (let* ((station (radio-f--get-current-station-data))
             (visual (plist-get station :visual)))
        (if (and visual-url
                 (not (string-empty-p visual-url)))
            (radio-f--fetch-artwork
             visual-url
             #'radio-f--view-gatekeeper)
          (radio-f--view-gatekeeper nil nil))))))

(defun radio-f--fetch-artwork (visual-url callback)
  "Retrieve the image returned by VISUAL-URL.

VISUAL-URL comes from the alist built by `radio-f--json-postmaster'.

CALLBACK is called with two arguments: the image data and its MIME type."
  (url-retrieve
   visual-url
   (lambda (status)
     (let ((retrieval-buffer (current-buffer)))
       (unwind-protect
           (if-let* ((error-data (plist-get status :error)))
               (progn
                 (message "Artwork retrieval error: %S" error-data)
                 (funcall callback nil nil))
             (goto-char (point-min))
             (let ((image-type
                    (when (re-search-forward
                           "^Content-Type:[ \t]*\\([^;\r\n]+\\)"
                           nil t)
                      (match-string-no-properties 1))))
               (goto-char (point-min))
               (if (re-search-forward "\r?\n\r?\n" nil t)
                   (funcall
                    callback
                    (buffer-substring-no-properties
                     (point)
                     (point-max))
                    image-type)
                 (let ((message-log-max nil))
                   (message "Could not find end of HTTP headers")))))
         (when (buffer-live-p retrieval-buffer)
           (kill-buffer retrieval-buffer)))))
   nil t t))

(defun radio-f--load-local-artwork (visual)
  (let* ((file (expand-file-name visual radio-f--directory))
         (coding-system-for-read 'no-conversion))
    (with-temp-buffer
      (set-buffer-multibyte nil)
      (insert-file-contents-literally file)
      (let* ((image-data (buffer-string))
             (image-type
              (pcase (image-type-from-file-name file)
                ('png  "image/png")
                ('jpeg "image/jpeg")
                ('webp "image/webp"))))
        (cons image-data image-type)))))

(defun radio-f--view-gatekeeper (image-data image-type)
  "Inspect the object returned from `radio-f--fetch-artwork' for image
data. If present, the object is sent to `radio-f--stylize-artwork.'
for further processing. If the object does not contain image data,
locally provided artwork, if present, is used instead.

IMAGE-DATA and IMAGE-TYPE are generated by either the callback from
`radio-f--fetch-artwork' or the locally provided artwork."
  (let* ((station (radio-f--get-current-station-data))
         (visual (plist-get station :visual))
         (artwork
          (if (and image-data
                   image-type
                   (string-prefix-p "image/" image-type))
              (cons image-data image-type)
            (when visual
              (radio-f--load-local-artwork visual))))
         (image
          (when artwork
            (radio-f--stylize-artwork
             (car artwork)
             (cdr artwork)))))
    (pcase radio-f-view-style
      ('frame
       (radio-f--create-frame-view image))
      ('window
       (radio-f--create-window-view image)))))

(defun radio-f--stylize-artwork (image-data image-type)
  "Return a presentation image made from IMAGE-DATA.

IMAGE-DATA and IMAGE-TYPE both come from the image returned
by `radio-f--fetch-artwork'.

The returned image's aspect ratio is preserved, with its height
or width, whichever is higher, set to the value of the custom variable
`radio-f-artwork-size'.  The border color is taken from the face
`radio-f-regular'.

When SVG support is available, stylize the artwork with rounded corners
and a rounded border; otherwise it returns a normally resized webp image
without the effect."
  (let* ((type
          (pcase image-type
            ("image/webp" 'webp)
            ("image/jpeg" 'jpeg)
            ("image/png"  'png)))
         (source-image (create-image image-data type t))
         (source-size (image-size source-image t))
         (source-width (car source-size))
         (source-height (cdr source-size))
         (size radio-f-artwork-size)
         (scale
          (/ (float size)
             (max source-width source-height)))
         (width
          (round (* source-width scale)))
         (height
          (round (* source-height scale))))
    (if (and (featurep 'svg)
             (image-type-available-p 'svg)
             (> radio-f-artwork-radius 0))
        (let* ((radius radio-f-artwork-radius)
               (stroke-width (* 2 radio-f-artwork-border-width))
               (half-stroke (/ stroke-width 2.0))
               (border-color
                (or (face-foreground 'radio-f-regular nil t)
                    (face-foreground 'default nil t)))
               (svg (svg-create width height))
               (clip-path
                (svg-clip-path
                 svg
                 :id "radio-f-artwork-clip")))
          (svg-rectangle
           clip-path
           0 0 width height
           :rx radius
           :ry radius)
          (svg-embed
           svg
           image-data
           image-type
           t
           :x 0
           :y 0
           :width width
           :height height
           :preserveAspectRatio "xMidYMid meet"
           :clip-path "url(#radio-f-artwork-clip)")
          (when (> radio-f-artwork-border-width 0)
            (svg-rectangle
             svg
             half-stroke
             half-stroke
             (- width stroke-width)
             (- height stroke-width)
             :rx (max 0 (- radius half-stroke))
             :ry (max 0 (- radius half-stroke))
             :fill "none"
             :stroke border-color
             :stroke-width stroke-width))
          (svg-image
           svg
           :width width
           :height height))
      (create-image
       image-data
       type
       t
       :width width
       :height height))))


;; == View control ======

(defvar radio-f--view-visible-p t
  "Visibility of the default view.  Non-nil when the view should
be visible.")

(defun radio-f--generate-buffer-name ()
  "Generate a buffer name for the current station.

The same name is used for all views."
  (format "*Radio F: Now Playing on %s*"
          (or radio-f--current-station
              "Radio F")))

(defun radio-f--configure-child-window (frame buffer)
  "Configure the child FRAME's root window to display its BUFFER."
  (let ((window (frame-root-window frame)))
    (set-window-buffer window buffer)
    (set-window-dedicated-p window t)
    (set-window-fringes window 0 0)
    (setq mouse-autoselect-window nil)
    (set-window-scroll-bars window 0 nil 0 nil)
    (set-window-margins window 1 1)
    window))

(defun radio-f--fit-child-frame (frame buffer)
  "Fit FRAME to BUFFER at a fixed width.

FRAME width is the value of `radio-f-artwork-size' plus
one character-width of horizontal padding on each side,
and its height is calculated after text wrapping."
  (when (and (frame-live-p frame)
             (buffer-live-p buffer))
    (let* ((window (frame-root-window frame))
           (char-width (frame-char-width frame))
           (horizontal-padding (* 2 char-width))
           (frame-width (+ radio-f-artwork-size
                           horizontal-padding))
           (frame-resize-pixelwise t))
      (set-window-buffer window buffer)
      (with-current-buffer buffer
        (setq-local truncate-lines nil)
        (setq-local word-wrap t))
      (set-frame-width frame frame-width nil t)
      (when radio-f--view-visible-p
        (make-frame-visible frame))
      (redisplay t)
      (with-current-buffer buffer
        (let* ((size
                (window-text-pixel-size
                 window
                 (point-min)
                 (point-max)
                 nil
                 nil
                 t))
               (content-height (cdr size))
               (vertical-padding
                (frame-char-height frame)))
          (set-frame-size
           frame
           frame-width
           (+ content-height vertical-padding)
           t)))
      (radio-f--position-child-frame frame))))

(defun radio-f--position-child-frame (frame)
  "Place FRAME at the bottom-right of its parent frame.

Keep it above the parent's mode line and echo area, with
a small external margin of one character height."
  (when-let* ((parent (frame-parent frame)))
    (let* ((bottom-windows
            (window-at-side-list parent 'bottom))
           (bottom-window
            (car bottom-windows))
           (mode-line-height
            (if bottom-window
                (window-mode-line-height bottom-window)
              0))
           (minibuffer-height
            (window-pixel-height
             (minibuffer-window parent)))
           (content-bottom
            (- (frame-pixel-height parent)
               minibuffer-height
               mode-line-height))
           (x-margin
            (* 2 (frame-char-width parent)))
           (y-margin
            (frame-char-height parent)))
      (set-frame-position
       frame
       (max 0
            (- (frame-pixel-width parent)
               (frame-pixel-width frame)
               x-margin))
       (max 0
            (- content-bottom
               (frame-pixel-height frame)
               y-margin))))))

(defun radio-f--reposition-on-resize (frame)
  "Reposition the child frame when its parent FRAME changes size."
  (when (and (frame-live-p radio-f--child-frame)
             (eq frame
                 (frame-parent radio-f--child-frame)))
    ;; Guard against possible race where a window can pass
    ;; `window-live-p' as its configuration is coming down.
    (let ((window
           (frame-root-window radio-f--child-frame)))
      (when (window-live-p window)
        (radio-f--position-child-frame
         radio-f--child-frame)))))

(defun radio-f-resize-window-view ()
  "Shrink the window view if it is larger than its buffer."
  (interactive)
  (let* ((buffer (get-buffer
                  (radio-f--generate-buffer-name)))
         (window (and buffer
                      (get-buffer-window buffer t))))
    (when (window-live-p window)
      (with-selected-window window
        (shrink-window-if-larger-than-buffer)))))

(defun radio-f--restore-window-view (buffer)
  "Display the restored window view BUFFER."
  (display-buffer-in-side-window
   buffer
   `((side . bottom)
     (slot . 0)
     (preserve-size . (nil . t))
     (window-parameters
      . ((radio-f-window . t)))))
  (unless (display-graphic-p)
    (radio-f-resize-window-view)))

(defun radio-f-toggle-view ()
  "Toggle visibility of the active Radio F view.

For frame view, hide or show the existing child frame.

For window view, delete the window when it is visible.  When
it is not visible, recreate the window and display the current
window view buffer.  The buffer itself stays alive and continues
to be rebuilt on track changes, waiting for the view to return
when the user calls this function again.

If the window view buffer has been killed, retrieve the cached
alist data from `radio-f--current-track-info', pass it to
`radio-f--refresh-window-view-buffer', and restore the view."
  (interactive)
  (pcase radio-f-view-style
    ('frame
     (when (frame-live-p radio-f--child-frame)
       (setq radio-f--view-visible-p
             (not radio-f--view-visible-p))
       (if radio-f--view-visible-p
           (progn
             (make-frame-visible radio-f--child-frame)
             (radio-f--fit-child-frame
              radio-f--child-frame
              (get-buffer (radio-f--generate-buffer-name)))
             (radio-f--position-child-frame
              radio-f--child-frame)
             (redisplay t)
             (let ((message-log-max nil))
               (message
                "Radio F: frame view restored.")))
         (make-frame-invisible
          radio-f--child-frame t)
         (let ((message-log-max nil))
           (message
            "Radio F: frame view disabled.")))))
    ('window
     (let* ((buffer-name
             ( radio-f--generate-buffer-name))
            (buffer
             (get-buffer buffer-name))
            (window
             (and buffer
                  (get-buffer-window buffer t))))
       (if (window-live-p window)
           (progn
             (delete-window window)
             (setq radio-f--view-visible-p nil)
             (let ((message-log-max nil))
               (message "Radio F: window view disabled.")))
         ;; Rebuild buffer on demand if the user kills it.
         (unless (buffer-live-p buffer)
           (setq buffer
                 (radio-f--restore-window-buffer)))
         (if (buffer-live-p buffer)
             (progn
               (radio-f--restore-window-view buffer)
               (setq radio-f--view-visible-p t)
               (let ((message-log-max nil))
                 (message "Radio F: window view restored.")))
           (message
            "Radio F: no track metadata is available.")))))
    (_
     (message
      "Radio F: unknown view style: %S. Check your view style setting."
      radio-f-view-style))))

(defun radio-f--delete-views ()
  "Delete all views."
  (remove-hook 'window-size-change-functions
               #'radio-f--reposition-on-resize)
  (remove-hook
   'radio-f-mode-hook
   #'radio-f--disable-pspm)
  (let* ((frame radio-f--child-frame)
         (buffer
          (if (frame-live-p frame)
              (window-buffer (frame-root-window frame))
            (get-buffer
             (radio-f--generate-buffer-name))))
         (win
          (and buffer
               (get-buffer-window buffer nil))))
    (when (frame-live-p frame)
      (delete-frame frame))
    (setq radio-f--child-frame nil)
    (when (and (window-live-p win)
               (not (window-minibuffer-p win))
               (not (eq win
                        (frame-root-window
                         (window-frame win)))))
      (delete-window win))
    (when (buffer-live-p buffer)
      (kill-buffer buffer))))


;; == Frame view ========

(defvar radio-f--child-frame nil
  "Floating controller child frame.")

(defun radio-f--create-child-frame (buffer)
  "Create a child frame displaying BUFFER.

BUFFER name is generated dynamically by `radio-f--generate-buffer-name'."
  (let* ((parent (selected-frame))
         (frame-resize-pixelwise t)
         (frame
          (make-frame
           `((parent-frame . ,parent)
             (minibuffer . nil)
             (undecorated . t)
             (skip-taskbar . t)
             (desktop-dont-save . t)
             (menu-bar-lines . 0)
             (tool-bar-lines . 0)
             (tab-bar-lines . 0)
             (vertical-scroll-bars . nil)
             (horizontal-scroll-bars . nil)
             (left-fringe . 0)
             (right-fringe . 0)
             (internal-border-width . 0)
             (border-width . 0)
             ;; A square border around a RoundRect looks
             ;; strange. No border for the child frame.
             (child-frame-border-width . 0)
             (no-other-frame . t)
             (no-accept-focus . t)
             (no-focus-on-map . t)
             (focus-follow-mouse . nil)
             (no-special-glyphs . t)
             (mouse-wheel-frame . ,parent)
             (unsplittable . t)
             (visibility . nil)))))
    (setq radio-f--child-frame frame)
    (set-face-background
     'child-frame-border
     (face-foreground 'default frame nil) frame)
    (radio-f--configure-child-window frame buffer)
    (radio-f--fit-child-frame frame buffer)
    (radio-f--position-child-frame frame)
    (when radio-f--view-visible-p
      (make-frame-visible frame))
    ;; Make background alpha zero on systems that support it.
    (when (memq window-system '(ns pgtk))
      (set-frame-parameter radio-f--child-frame 'alpha-background 0))
    (add-hook 'radio-f-mode-hook
              #'radio-f--disable-pspm)
    (add-hook 'window-size-change-functions
              #'radio-f--reposition-on-resize)
    frame))

(defun radio-f--create-frame-view (image)
  "Initialize frame view's child frame."
  (let ((buffer
         (get-buffer-create
          (radio-f--generate-buffer-name))))
    (unless (frame-live-p radio-f--child-frame)
      (radio-f--create-child-frame buffer))
    (radio-f--refresh-frame-view-buffer buffer image)
    (radio-f--fit-child-frame
     radio-f--child-frame buffer)
    (radio-f--position-child-frame
     radio-f--child-frame)))

(defun radio-f--refresh-frame-view-buffer (buffer image)
  "Show the frame view buffer."
    (let-alist radio-f--current-track-info
      (with-current-buffer buffer
        (let ((inhibit-read-only t))
          (erase-buffer)
          (radio-f-mode)
          (setq-local mode-line-format nil
                      header-line-format nil
                      truncate-lines nil
                      word-wrap t
                      desktop-save-buffer nil
                      mouse-autoselect-window nil
                      show-trailing-whitespace nil)
          (unless (eq radio-f-show-artwork nil)
            (insert "\n")
            (when image
              (let* ((artwork-marker
                      (copy-marker (point) nil))
                     (after-artwork
                      (radio-f--insert-frame-artwork
                       buffer artwork-marker image)))
                (when after-artwork
                  (goto-char after-artwork))))
            (insert "\n"))
          (when radio-f-show-track-info
            (insert "\n")
            (radio-f--insert-track-info))
          (when radio-f-show-track-timeline
            (insert "\n\n")
            (radio-f--insert-track-timeline))
          (setq buffer-read-only t)
          (goto-char (point-min)))))
    buffer)


;; == Window view =======

(defun radio-f--create-window-view (image)
  "Create Radio F's window view."
  (let ((buffer
         (radio-f--refresh-window-view-buffer image)))
    (display-buffer-in-side-window
     buffer
     `((side . bottom)
       (slot . 0)
       (preserve-size . (nil . t))
       (window-parameters
        . ((radio-f-window . t)))))
    (unless (display-graphic-p)
      (radio-f-resize-window-view))))

(defun radio-f--refresh-window-view-buffer (image)
  "Show the window view buffer."
  (let ((buffer (get-buffer-create
                 (radio-f--generate-buffer-name))))
    (let-alist radio-f--current-track-info
      (with-current-buffer buffer
        (let ((inhibit-read-only t))
          (erase-buffer)
          (radio-f-mode)
          ;; (unless (eq radio-f-show-artwork nil)
          ;;   (insert "\n")
          ;;   (when image
          ;;     (let* ((artwork-marker
          ;;             (copy-marker (point) nil))
          ;;            (after-artwork
          ;;             (radio-f--insert-frame-artwork
          ;;              buffer artwork-marker image)))
          ;;       (when after-artwork
          ;;         (goto-char after-artwork))))
          ;;   (insert "\n"))
          ;; (when (display-graphic-p)
          ;;   (insert "\n"))
          (when radio-f-show-track-info
            (radio-f--insert-track-info))
          (insert "\n\n")
          (when radio-f-show-track-timeline
            (radio-f--insert-track-timeline))
          (setq buffer-read-only t)
          (goto-char (point-min))
          ;; force window resize
          (radio-f-resize-window-view))))
    buffer))

(defun radio-f--restore-window-buffer ()
  "Reconstruct and return the current window view buffer."
  (when radio-f--current-track-info
    (radio-f--refresh-window-view-buffer)))


;; == Inserts ===========

(defun radio-f--insert-track-info ()
  "Insert current station track metadata into the Radio F buffer."
  (let-alist radio-f--current-track-info
    (when .artist
      (if (eq radio-f-show-station-name nil)
          (insert (propertize .artist 'face 'radio-f-bold) "\n")
        (insert (propertize .name 'face 'radio-f-bold) "\n")
        (insert (propertize .artist 'face 'radio-f-regular) "\n")))
    (when .title
      (insert (propertize .title 'face 'radio-f-regular)))))

(defun radio-f--insert-window-artwork (buffer marker image)
  "Insert IMAGE into BUFFER at MARKER."
  (let (after-artwork)
  (when (and (buffer-live-p buffer)
             (marker-position marker))
    (with-current-buffer buffer
      (let ((inhibit-read-only t))
          (goto-char marker)
          (insert-image image)))
    (set-marker marker nil))
    after-artwork))

(defun radio-f--insert-frame-artwork (buffer marker image)
  "Insert IMAGE into BUFFER at MARKER and refit the child frame."
  (let (after-artwork)
    (unwind-protect
        (when (and (buffer-live-p buffer)
                   (markerp marker)
                   (marker-buffer marker)
                   (marker-position marker)
                   (frame-live-p radio-f--child-frame))
          (let* ((frame radio-f--child-frame)
                 (window (frame-root-window frame))
                 scaled-image
                 available-width)
            (set-window-margins window 1 1)
            (redisplay t)
            (setq available-width
                  (window-body-width window t))
            (setq scaled-image (copy-tree image))
            (setcdr scaled-image
                    (plist-put (cdr scaled-image)
                               :max-width
                               available-width))
            (with-current-buffer buffer
              (let ((buffer-read-only nil)
                    (inhibit-read-only t))
                (goto-char marker)
                (insert-image scaled-image)
                (setq after-artwork (point))))
            (redisplay t)
            (radio-f--fit-child-frame frame buffer)
            (radio-f--position-child-frame frame)))
      (when (markerp marker)
        (set-marker marker nil)))
    after-artwork))

(defun radio-f--insert-track-timeline ()
  "Insert the timeline for the current track or program."
  (let-alist radio-f--current-track-info
    ;; Radio France runs their times as (- now .start).
    ;; This isn't quite right, as the JSON is, by necessity,
    ;; always early. Their timeline invariably shows songs
    ;; starting with 30+ seconds having already elapsed.
    ;;
    ;; Always show the time as starting at 0:00 for any
    ;; track that is under 10 minutes long, and show the
    ;; elapsed time playing for anything that goes over
    ;; that.
    (when (and .fetch-time .start .end)
      (let* ((now (float-time))
             (length (- .end .start))
             (played
              (if (>= length 600)
                  (- now .start)
                (- now .fetch-time))))
        ;; Showing (4:12/3:48) for a track looks wrong, too.
        ;; When `played' time exceeds `length', kill the timer.
        ;; The rest of the view remains until the value of
        ;; `.cover' changes.
        (if (>= played length)
            (radio-f--reinitialize-timeline)
          (insert
           (propertize
            (format "%s/%s"
                    (radio-f--format-track-time played)
                    (radio-f--format-track-time length))
            'face 'radio-f-timeline
            'radio-f-track-timeline t)))))))


;; == Track Timeline ======

;; Yes, the track timeline is disable by default.  this is by design.
;; See README.md for details.

(defvar radio-f--timeline-timer nil
  "Timer used to update the current track timeline.")

(defun radio-f--format-track-time (seconds)
  "Format SECONDS as M:SS, or H:MM:SS when program is one hour or longer."
  (let* ((seconds (floor seconds))
         (hours (/ seconds 3600))
         (minutes (% (/ seconds 60) 60))
         (seconds (% seconds 60)))
    (if (> hours 0)
        (format "%d:%02d:%02d"
                hours minutes seconds)
      (format "%d:%02d"
              minutes seconds))))

(defun radio-f--refresh-timeline-in-buffer (buffer)
  "Refresh the existing track timeline in BUFFER."
  (when (buffer-live-p buffer)
    (with-current-buffer buffer
      (let ((position
             (text-property-any
              (point-min)
              (point-max)
              'radio-f-track-timeline
              t)))
        (when position
          (let ((inhibit-read-only t)
                (timeline-end
                 (or
                  (next-single-property-change
                   position
                   'radio-f-track-timeline)
                  (point-max))))
            (delete-region position timeline-end)
            (goto-char position)
            (radio-f--insert-track-timeline)))))))

(defun radio-f--update-track-timeline ()
  "Update the track timeline in all live views."
  (when-let* ((buffer (get-buffer (radio-f--generate-buffer-name))))
    (radio-f--refresh-timeline-in-buffer buffer)))

(defun radio-f--reinitialize-timeline ()
  "Restart the Radio F timeline timer."
  (when (timerp radio-f--timeline-timer)
    (cancel-timer radio-f--timeline-timer)
    (setq radio-f--timeline-timer nil))
  (setq radio-f--timeline-timer
        (run-at-time 1 1 #'radio-f--update-track-timeline)))


;; == Timing control =============================

(defun radio-f--kill-timeline ()
  "Turn off the track timeline timer and reset the variables that use it."
  (when (timerp radio-f--timeline-timer)
    (cancel-timer radio-f--timeline-timer)
    (setq radio-f--timeline-timer nil)))

(defun radio-f--kill-timer ()
  "Turn off the JSON timer and reset the variables that use it."
  (when (timerp radio-f--timer)
    (cancel-timer radio-f--timer)
    (setq radio-f--timer nil)))


;; == Transport control =========================

(defun radio-f--send-command (command &optional value)
  "Send COMMAND to the configured external player.

VALUE is used by commands requiring an argument, such as `volume'."
  (pcase radio-f-player-program
    ('mpv
     (pcase command
       ('pause
        (radio-f--send-mpv-command
         '("cycle" "pause")))
       ('stop
        (radio-f--send-mpv-command
         '("quit")))
       ('volume
        (radio-f--send-mpv-command
         (list "set_property" "volume" value)))
       (_
        (error "Unsupported mpv command: %S" command))))
    ('vlc
     (pcase command
       ('pause
        (radio-f--send-vlc-command "pause"))
       ('stop
        (radio-f--send-vlc-command "shutdown"))
       ;; VLC volume is an 8-bit value; give it the
       ;; numbers it expects to see.
       ('volume
        (radio-f--send-vlc-command
         (format "volume %d"
                 (round (* value 2.56)))))
       (_
        (error "Unsupported VLC command: %S" command))))
    (_
     (error "Unsupported player: %S"
            radio-f-player-program))))

(defun radio-f--send-mpv-command (command)
  "Send COMMAND to mpv's JSON IPC socket and return its response.

COMMAND must be a list representing an mpv command, such as
\\='(\"set_property\" \"volume\" 50\).

The return value is an alist parsed from mpv's JSON response."
  (unless (file-exists-p "/tmp/radio-f-mpv.sock")
    (error "mpv IPC socket does not exist"))
  (let* ((buffer
          (generate-new-buffer " *radio-f-mpv-response*"))
         (process
          (make-network-process
           :name "radio-f-mpv-command"
           :family 'local
           :service "/tmp/radio-f-mpv.sock"
           :buffer buffer
           :coding 'utf-8
           :noquery t))
         (deadline (+ (float-time) 0.05))
         response)
    (unwind-protect
        (progn
          (process-send-string
           process
           (concat
            (json-serialize
             `((command . ,(vconcat command))))
            "\n"))
          ;; NOTE: mpv terminates each JSON response with a newline!
          (while (and (process-live-p process)
                      (< (float-time) deadline)
                      (with-current-buffer buffer
                        (not (search-forward "\n" nil t))))
            (accept-process-output process 0.05))
          (setq response
                (with-current-buffer buffer
                  (goto-char (point-min))
                  (unless (search-forward "\n" nil t)
                    (error "Timed out waiting for mpv response"))
                  (json-parse-string
                   (buffer-substring-no-properties
                    (point-min)
                    (1- (point)))
                   :object-type 'alist
                   :array-type 'list
                   :null-object nil
                   :false-object nil)))
          (unless (equal (alist-get 'error response) "success")
            (error "mpv command failed: %s"
                   (alist-get 'error response)))
          response)
      (when (process-live-p process)
        (process-send-eof process)
        (delete-process process))
      (kill-buffer buffer))))

(defun radio-f--query-vlc-command (command)
  "Send COMMAND to VLC and return its textual response."
  (let* ((buffer
          (generate-new-buffer
           " *radio-f-vlc-response*"))
         (process
          (make-network-process
           :name "radio-f-vlc-query"
           :family 'ipv4
           :host "127.0.0.1"
           ;; Port is "1971" because FIP started in 1971.
           :service 1971
           :buffer buffer
           :coding 'utf-8
           :noquery t))
         (deadline (+ (float-time) 1.0)))
    (unwind-protect
        (progn
          (while (and (< (float-time) deadline)
                      (with-current-buffer buffer
                        (not (string-suffix-p
                              "> "
                              (buffer-string)))))
            (accept-process-output process 0.05))
          (with-current-buffer buffer
            (erase-buffer))
          (process-send-string process
                               (concat command "\n"))
          (setq deadline (+ (float-time) 0.5))
          (while (and (< (float-time) deadline)
                      (with-current-buffer buffer
                        (not (string-suffix-p
                              "> "
                              (buffer-string)))))
            (accept-process-output process 0.05))
          (with-current-buffer buffer
            (let ((response (buffer-string)))
              ;; Clean up the prompt.
              (setq response
                    (replace-regexp-in-string
                     "\r" "" response))
              (setq response
                    (string-remove-suffix
                     "> " response))
              (string-trim response))))
      (when (process-live-p process)
        (delete-process process))
      (kill-buffer buffer))))

(defun radio-f--send-vlc-command (command)
  "Send COMMAND to VLC's RC interface."
  (let ((process
         (make-network-process
          :name "radio-f-vlc-command"
          :family 'ipv4
          :host "127.0.0.1"
          ;; Port is "1971" because FIP started in 1971.
          :service 1971
          :coding 'utf-8
          :noquery t)))
    (unwind-protect
        (process-send-string process
                             (concat command "\n"))
      (when (process-live-p process)
        (process-send-eof process)
        (delete-process process)))))

(defun radio-f--wait-for-player-control ()
  "Wait briefly after startup before interacting with the active player's
remote control interface."
  (let ((deadline (+ (float-time) 1.0))
        ready)
    (while (and (not ready)
                (< (float-time) deadline))
      (setq ready
            (pcase radio-f-player-program
              ('mpv
               (file-exists-p "/tmp/radio-f-mpv.sock"))
              ('vlc
               (condition-case nil
                   (let ((process
                          (make-network-process
                           :name "radio-f-vlc-probe"
                           :family 'ipv4
                           :host "127.0.0.1"
                           ;; Port is "1971" because FIP started in 1971.
                           :service 1971
                           :noquery t)))
                     (delete-process process)
                     t)
                 (file-error nil)))
              (_ t)))
      (unless ready
        (sleep-for 0.25)))
    ready))


;; == Playback controls =========================

(defvar radio-f--current-volume nil
  "Current volume level of the player process.")

(defvar radio-f--previous-volume nil
  "Record the value of `radio-f--current-volume' before volume changes.")

(defvar radio-f--session-stream-level nil
  "Record a different stream level for `radio-f-audio-start` to use if the
user has requested it.")

(defun radio-f-change-stream-level ()
  "Change the stream level for the current Radio F session."
  (interactive)
  (let* ((station (radio-f--get-current-station-data))
         (carrier (plist-get station :carrier))
         (streams
          (pcase carrier
            ('bbc radio-f--bbc-streams)
            ('radio-france radio-f--radio-france-streams)
            ('rte radio-f--rte-streams)
            ('sbfm radio-f--sbfm-streams)
            ('br radio-f--br-streams)
            ('bremen radio-f-bremen-streams)
            ('dlr radio-f--dlr-streams)
            ('mdr radio-f--mdr-streams)
            ('ndr radio-f--ndr-streams)
            ('wdr radio-f--wdr-streams)
            ('hr radio-f--hr-streams)
            ('sr radio-f--sr-streams)
            ('swr radio-f--swr-streams)
            ('rbb radio-f--rbb-streams)
            ('rtbf radio-f--rtbf-streams)
            ('cbc radio-f--cbc-streams)
            ('err radio-f--err-streams)
            ('orf radio-f--orf-streams)
            ('ruv radio-f--ruv-streams)
            ('rai radio-f--rai-streams)
            ('yle radio-f--yle-streams)
            ('lrt radio-f--lrt-streams)
            ('pbs radio-f--pbs-streams)
            ('abc radio-f--abc-streams)
            ('rnz radio-f--rnz-streams)))
         (levels
          (seq-filter
           (lambda (level)
             (memq level '(One Two Three Four)))
           (mapcar #'car streams)))
         (level
          (intern
           (completing-read
            "Select stream level: "
            (mapcar #'symbol-name levels)
            nil t nil t nil nil))))
         ;; Set session stream level and restart stream.
         (setq radio-f--session-stream-level level)
         (radio-f-audio-stop)
         (radio-f-audio-start)))

(defun radio-f-volume-up ()
  "Increase playback volume by two points."
  (interactive)
  (setq radio-f--previous-volume radio-f--current-volume)
  ;; VLC's GUI lets you set the volume up to 125%, and mpv
  ;; shows up to 130% in its default install. Give users
  ;; the numbers they would normally see.
  ;;
  ;; Protect your hearing, kids!
  (pcase radio-f-player-program
    ((or 'mpv 'vlc)
    (setq radio-f--current-volume
        (min 130
             (+ radio-f--current-volume 2)))
    (radio-f--send-command 'volume radio-f--current-volume)
    (let ((message-log-max nil))
  (message "Radio F volume: %d"
           radio-f--current-volume)))
    ('emms
     (emms-volume-raise))
    (_
     (error "Unknown player: %S"
            radio-f-player-program))))

(defun radio-f-volume-down ()
  "Decrease playback volume by two points."
  (interactive)
  (setq radio-f--previous-volume radio-f--current-volume)
 (pcase radio-f-player-program
    ((or 'mpv 'vlc)
    (setq radio-f--current-volume
        (max 0
             (- radio-f--current-volume 2)))
    (radio-f--send-command 'volume radio-f--current-volume)
    (let ((message-log-max nil))
      (message "Radio F volume: %d"
               radio-f--current-volume)))
    ('emms
     (emms-volume-lower))
    (_
     (error "Unknown player: %S"
            radio-f-player-program))))

(defun radio-f-reset-volume ()
  "Reset volume to its default level, as defined in `radio-f-default-volume'."
  (interactive)
  (setq radio-f--current-volume radio-f-preferred-volume)
  (radio-f--send-command 'volume
                           radio-f-preferred-volume)
  (let ((message-log-max nil))
    (let ((message-log-max nil))
      (message "Radio F reset to: %d"
               radio-f--current-volume))))

(defun radio-f-mute-audio ()
  "Toggle audio mute for the default player."
  (interactive)
  (if (eq radio-f--current-volume 0)
      (progn
        (radio-f--send-command 'volume radio-f--previous-volume)
        (setq radio-f--current-volume radio-f--previous-volume)
    (let ((message-log-max nil))
      (message "Radio F: audio restored."
               radio-f--current-volume)))
    (progn
      (setq radio-f--previous-volume radio-f--current-volume)
      (radio-f--send-command 'volume 0)
      (setq radio-f--current-volume 0)
    (let ((message-log-max nil))
      (message "Radio F: audio muted."
               radio-f--current-volume)))))

(defun radio-f-pause-audio ()
  "Toggle playback pause for the default player."
  (interactive)
  (pcase radio-f-player-program
    ('emms
     (emms-pause))
    ((or 'mpv 'vlc)
     (radio-f--send-command 'pause))
    (_
     (error "Unknown player: %S"
            radio-f-player-program))))

(defun radio-f-audio-start ()
  "Start playing the live stream of the current station."
  (interactive)
  (let ((stream-url
         (radio-f--get-stream-url)))
    (if (not stream-url)
        (message "No audio stream available for station: %s"
                 radio-f--current-station)
      ;; Stop any existing playback before starting a new player.
      (radio-f-audio-stop)
      (radio-f-control-mode 1)
      (condition-case err
          (pcase radio-f-player-program
            ('emms
             (emms-play-url stream-url))
            ('mpv
             (when (file-exists-p "/tmp/radio-f-mpv.sock")
               (radio-f--clear-mpv-socket))
             (setq radio-f--player-process
                   (make-process
                    :name "radio-f-mpv"
                    :buffer nil
                    :command
                    (list
                     "mpv"
                     "--no-video"
                     "--really-quiet"
                     "--idle"
                     "--input-ipc-server=/tmp/radio-f-mpv.sock"
                     stream-url)
                    :noquery t))
             (radio-f--send-command 'volume radio-f-default-volume)
             (unless (process-live-p radio-f--player-process)
               (error "mpv started but died immediately")))
            ('vlc
               (setq radio-f--player-process
                     (make-process
                      :name "radio-f-vlc"
                      :buffer nil
                      :command
                      (list
                       "vlc"
                       "-I" "rc"
                       ;; Port is "1971" because FIP started in 1971.
                       "--rc-host=127.0.0.1:1971"
                       "--rc-fake-tty"
                       "--no-video"
                       "--quiet"
                       "--network-caching=1500"
                       stream-url)
                      :noquery t))
             (unless (process-live-p radio-f--player-process)
               (error "VLC started but died immediately")))
            (_
             (error "Unknown player: %S"
                    radio-f-player-program)))
        (radio-f--wait-for-player-control)
        ;; VLC saves its volume level after shutdown, and
        ;; the --volume flag is no longer supported?
        ;;
        ;; Pourquoi, VLC?  Pourquoi?
        (radio-f--send-command 'volume radio-f-default-volume)
        (error
         (radio-f--log-error "audio-start" err)
         (message
          "Radio F Error: Failed to start player. See /tmp/fip-errors.log")
         (setq radio-f--player-process nil))))))

(defun radio-f-audio-stop ()
  "Stop audio playback."
  (interactive)
  (pcase radio-f-player-program
    ('emms
     (emms-stop))
    ('mpv
     (condition-case nil
         (radio-f--send-mpv-command '("quit"))
       (error nil))
     (ignore-errors
       (delete-file "/tmp/radio-f-mpv.sock")))
    ('vlc
     (condition-case nil
         (radio-f--send-vlc-command "shutdown")
       (error nil)))
    (_
     (error "Unsupported player: %S"
            radio-f-player-program)))
  (setq radio-f--player-process nil))


;; == Private helper functions ==================

(defconst radio-f--track-log-buffer-name
  "*Radio F Track Log*"
  "Name of the buffer used to record incoming track data.")

(defconst radio-f--alist-buffer-name
  "*Radio F - Alist Dump*"
  "Name of the buffer used to dump the alist of `radio-f--current-track-info'.")

(defconst radio-f--current-date-time-format
  "%a %b %d %H:%M:%S %Z %Y")

;; I told you, it's a surprise. Don't spoil it.
(defun radio-f--all-station-names ()
  "List all station names, with the preferred station appearing first."
  (let* ((stations
          (mapcar
           (lambda (station)
             (plist-get (cdr station) :name))
           (radio-f--stations)))
         (default radio-f-default-station))
    (if (member default stations)
        (cons default
              (delete default
                      (copy-sequence stations)))
      stations)))

(defun radio-f--favorite-stations-names ()
  "List favorite station names, with the preferred station appearing first."
  (let* ((stations
          (mapcar
           (lambda (station)
             (plist-get (cdr station) :name))
           (radio-f--stations)))
         (stations
          (if radio-f-favorite-stations
              (seq-filter
               (lambda (name)
                 (member name radio-f-favorite-stations))
               stations)
            stations))
         (default radio-f-default-station))
    (if (member default stations)
        (cons default
              (delete default (copy-sequence stations)))
      stations)))

(defun radio-f--record-track-log ()
  "Log the current time and track data to the buffer defined in
`radio-f--track-log-buffer-name'.  Time returned is in the user's
local timezone, not the current station's timezone."
       (interactive)
       (let-alist radio-f--current-track-info
         (with-current-buffer
             (get-buffer-create radio-f--track-log-buffer-name)
           (let ((inhibit-read-only t))
             (goto-char (point-max))
             (unless (= (point) (point-min))
               (insert "\n"))
             (insert (format-time-string
                      radio-f--current-date-time-format) "\n")
             (insert (or .artist "No Artist") "\n")
             (insert (or .title "No Title") "\n")
             (insert (or .visual-url "No Artwork URL") "\n")))))

(defun radio-f--dump-current-track-data ()
  "Dump the current track's info alist into the buffer defined
in `radio-f--alist-buffer-name'."
  (interactive)
  (when radio-f--current-track-info
    (with-current-buffer
        (get-buffer-create radio-f--alist-buffer-name)
      (let ((inhibit-read-only t))
        (goto-char (point-max))
        (insert "\n")
        (insert (format-time-string
                 radio-f--current-date-time-format
                 (current-time)))
        (insert "\n")
        (prin1 radio-f--current-track-info (current-buffer))
        (insert "\n")))))

(defun radio-f--prune-error-log ()
  "Delete the error log if it is more than a week old."
  (let* ((log-file "/tmp/radio-f-errors.log"))
    (when (file-exists-p log-file)
      (let* ((attrs (file-attributes log-file))
             (mtime (file-attribute-modification-time attrs))
             (age (float-time
                   (time-subtract (current-time) mtime))))
        ;; 168 hours = 604800 seconds
        (when (> age (* 168 60 60))
          (delete-file log-file))))))

(defun radio-f--set-frame-transparency (number)
  "Set the alpha value of the Frame view display.

NUMBER is the alpha value from from 0-100.

Does not work reliably in many operating systems and graphical
environments, X11 and Wayland in particular."
  (interactive "nInput transparency level (0-100): ")
    (set-frame-parameter radio-f--child-frame 'alpha-background number))

(defun radio-f--log-error (context err)
  "Log an error to /tmp/fip-errors.log with timestamp and CONTEXT.

CONTEXT is the function reporting the error.

ERR is the error sent to the Emacs \*Message\* buffer."
  (let ((log-file "/tmp/fip-errors.log")
        (timestamp (format-time-string "[%Y-%m-%d %H:%M:%S]")))
    (with-temp-buffer
      (insert (format "%s ERROR (%s): %s\n" timestamp context err))
      (append-to-file (point-min) (point-max) log-file))))

(defun radio-f--clear-mpv-socket ()
  "Clear mpv's Unix socket."
  (let ((socket "/tmp/radio-f-mpv.sock"))
    (when (file-exists-p socket)
      (delete-file socket))))

(defun radio-f--get-window-view-height ()
  "Retrieve the window view height."
  (interactive)
  (let* ((buf
          (get-buffer
           ( radio-f--generate-buffer-name)))
         (radio-f-window
          (and buf
               (get-buffer-window buf))))
    (when (window-live-p radio-f-window)
      (window-pixel-height radio-f-window))))

(defun radio-f--set-window-view-height (height)
  "Set the window view to HEIGHT pixels."
  (interactive "nWindow height in pixels: ")
  (let* ((buf
          (get-buffer
           ( radio-f--generate-buffer-name)))
         (win
          (and buf
               (get-buffer-window buf))))
    (when (window-live-p win)
      (let ((delta
             (- height
                (window-pixel-height win))))
        (window-resize win delta nil nil t)))))

(defun radio-f--dump-stations ()
  "Dump all supported Radio F stations into the buffer defined
in `radio-f--alist-buffer-name'."
  (interactive)
  (let ((stations (radio-f--all-station-names)))
    (with-current-buffer
        (get-buffer-create radio-f--alist-buffer-name)
      (let ((inhibit-read-only t))
        (goto-char (point-max))
        (prin1 stations (current-buffer))
        (insert "\n")))))

(defun radio-f--dump-station-json ()
  "Dump a station's JSON feed to the buffer `JSON-Output'."
  (interactive "sInput URL: ")
  (with-current-buffer
      (get-buffer-create "JSON-Output")
    (url-insert-file-contents %s)))

(defmacro radio-f--set-vars (value &rest vars)
  "Assign the same VALUE to a list of VARS."
  `(progn ,@(mapcar
             (lambda (x)
               (list 'setq x value))
             vars)))

;; == Public functions ==

;;;###autoload
(defun radio-f (&optional station)
  "Play a radio station.  Its current track information is displayed
in a dynamically refreshing temporary buffer.

STATION is the desired station to play.  When called with no arguments,
the station played is governed by the custom variable
`radio-f-default-station'."
  (interactive)
  ;; Load the preferred carriers before doing anything else.
  (radio-f--load-carriers)
  ;; Provide a good view setting for TUI Emacs.
  (unless (display-graphic-p)
    (setq radio-f-view-style 'window
          radio-f-show-artwork nil
          radio-f-show-track-timeline nil))
  ;; Clear out any previous state that may still be lingering about.
  (radio-f-down)
  (radio-f--clear-mpv-socket)
  (setq station (or station
                    radio-f-default-station))
  (radio-f--prune-error-log)
  (let ((chosen-station (if (or (null station)
                                (string-empty-p station))
                            radio-f-default-station
                          station)))
    (setq radio-f--current-station chosen-station)
    (setq radio-f--current-volume radio-f-default-volume)
    (radio-f-audio-start)
    (let ((message-log-max nil))
      (message "Starting stream for %s" chosen-station))
    (when radio-f-show-track-timeline
      (setq radio-f--timeline-timer
            (run-at-time 1 1 #'radio-f--update-track-timeline)))
    ;; Hold on to your lily-white butts.
    (setq radio-f--timer
          (run-at-time 0 20 #'radio-f--fetch-json))))

;;;###autoload
(defun radio-f-down ()
  "Stop audio playback, remove the view, and reset all program state."
  (interactive)
  (radio-f-audio-stop)
  (radio-f--delete-views)
  (radio-f--kill-timeline)
  (radio-f--kill-timer)
  (radio-f--set-vars nil
   radio-f--current-station
   radio-f--player-process
   radio-f--current-volume
   radio-f--previous-volume
   radio-f--timer
   radio-f--current-item-id
   radio-f--current-track-info
   radio-f--child-frame
   radio-f--timeline-timer)
  (setq radio-f--view-visible-p t)
  (radio-f-control-mode -1)
  (radio-f--clear-mpv-socket)
  (let ((message-log-max nil))
    (message "Radio F: Stopped.")))

;;;###autoload
(defun radio-f-change-station ()
  "Switch to a different STATION from your favorites list."
  (interactive)
  ;; Try to keep the station order consistent by asking the
  ;; reader to ignore completion history, but doesn't always
  ;; succeed.  YMMV.
  (let* ((favorite-picked
          (completing-read
           "Choose Station: "
           (radio-f--favorite-stations-names)
           nil t nil t nil nil)))
    (setq radio-f--current-station favorite-picked)
    (radio-f--delete-views)
    (radio-f--kill-timer)
    (when radio-f-show-track-timeline
      (radio-f--reinitialize-timeline))
    ;; Keep holding onto those lily-white butts.
    (setq radio-f--timer
          (run-at-time 0 20 #'radio-f--fetch-json))
    (let ((message-log-max nil))
      (message "Radio F: You are listening to %s." favorite-picked))
    (radio-f-audio-start)))

;; SURPRISE!!
;;;###autoload
(defun radio-f-change-to-any-station (&optional station)
  "Switch to a different STATION.

STATION is any station from all carriers."
  (interactive)
  ;; Try to keep the station order consistent by asking the
  ;; reader to ignore completion history, but doesn't always
  ;; succeed.  YMMV.
   (unless station
    (setq station
           (completing-read
            "Choose Station: "
           (radio-f--all-station-names)
           nil t nil t nil nil)))
   (setq radio-f--current-station station)
   (radio-f--delete-views)
   (radio-f--kill-timer)
   (when radio-f-show-track-timeline
    (radio-f--reinitialize-timeline))
  ;; Keep holding onto those lily-white butts.
  (setq radio-f--timer
        (run-at-time 0 20 #'radio-f--fetch-json))
  (let ((message-log-max nil))
    (message "Radio F: Now listening to %s." station))
  (radio-f-audio-start))

;;;###autoload
(defun radio-f-dark-mode ()
  "Start Radio F with its view hidden.  While hidden, the view continues
to refresh with new track information and timeline data.  The view will
remain hidden until the command `radio-f-toggle-view' displays the view."
  (interactive)
  (let ((radio-f--view-visible-p nil))
    (radio-f)))

(defun radio-f-play-default-station ()
  "Switch back to the preferred station."
  (interactive)
  (radio-f-change-to-any-station
   radio-f-default-station))

;; SURPRISE!!
(defun radio-f-surprise-me ()
  "Tune to a random station."
  (interactive)
  (let* ((stations
          (radio-f--load-all-stations))
         (station
          (nth (random (length stations))
               stations))
         (name
          (plist-get (cdr station) :name)))
    (radio-f-change-to-any-station name)))

(defun radio-f-browse-station-page ()
  "Open a browser to the page of the currently playing station."
  (interactive)
  (let* ((station
          (radio-f--get-current-station-data))
         (carrier
          (plist-get station :carrier))
         (template
          (radio-f--get-station-page-template carrier)))
    (browse-url
     (radio-f--expand-url template station))))


;; == Housekeeping ======

(radio-f--prune-error-log)

(provide 'radio-f)
