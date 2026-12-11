;; --- Package setup: tell Emacs where to download packages ---
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Make sure use-package is available
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

;; Keep M-x customize's auto-writes out of this file, in their own file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

;; Centralize backups and auto-save files
(setq backup-directory-alist
      '(("." . "~/.emacs.d/backups/")))

(setq auto-save-file-name-transforms
      '((".*" "~/.emacs.d/auto-saves/" t)))

;; Cheatsheet: list every keybinding set via use-package's `:bind` below.
;; Auto-generated from the config itself, so it can't go stale.
(global-set-key (kbd "C-c c h") #'describe-personal-keybindings)

;; Prevent tab-based identation
(setq-default indent-tabs-mode nil)

;; Motion plugin - jump by typing chars
(use-package avy
  :ensure t                          ;; auto-download avy if missing
  :bind (("C-c l" . avy-goto-char-timer)
         ("C-c k" . avy-goto-char-2)))

;; Nice word wrap, no backslashes
(global-visual-line-mode 1)
;; leave Treemacs alone
(add-hook 'treemacs-mode-hook (lambda () (visual-line-mode -1)))

(defun my-avy-insert-remote-symbol ()
  "Jump with avy, grab the symbol there, insert it back at point."
  (interactive)
  (let ((win (selected-window))
        (pt (point))
        (avy-all-windows t))
    (call-interactively #'avy-goto-symbol-1)
    (let ((sym (thing-at-point 'symbol)))
      (select-window win)
      (goto-char pt)
      (insert sym))))

;; --- Ctrl-P equivalent: fuzzy-find files in the current project ---
;; project.el (file search + project-root detection) ships with Emacs
;; itself, already bound to `C-x p f`. These two packages just make its
;; matching/UI fuzzy instead of exact-prefix.
(use-package vertico                 ;; minimal vertical completion UI
  :ensure t
  :init
  (vertico-mode 1))

(use-package orderless                ;; lets you type words out of order,
  :ensure t                           ;; like ctrlp/fzf-style fuzzy matching
  :custom
  (completion-styles '(orderless basic))
  (orderless-matching-styles '(orderless-flex))  ;; scattered-letter matching,
                                                  ;; e.g. "srcljmawea" -> src/cljs/.../weather_...
  (completion-category-overrides
   '((file (styles basic partial-completion))         ;; C-x C-f: normal per-directory TAB
     (project-file (styles orderless partial-completion))))) ;; C-x p f: fuzzy, ctrlp-style

;; --- Surround equivalent: add/change/delete wrapping pairs ---
;; Not evil-surround (that needs full evil-mode, which you don't have) -
;; embrace is a standalone package scoped to just this one feature.
;; C-c s opens a menu: a = add, c = change, d = delete, then pick the pair.
(use-package embrace
  :ensure t
  :bind ("C-c s" . embrace-commander))

;; --- Select inside/around parens, quotes, etc. (like vim's ci"/di() ---
;; Not identical: instead of one command per text-object, this grows the
;; selection outward one semantic unit at a time (word -> string contents
;; -> string incl. quotes -> enclosing sexp -> ...). Press C-c e repeatedly
;; to keep growing; C-- C-c e shrinks back in.
(use-package expand-region
  :ensure t
  :bind ("C-c e" . er/expand-region))

;; --- rnu + jump-to-line: built into Emacs, no package needed ---
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
;; Jump to line is already bound: M-g g (or M-g M-g)

;; --- NERDTree equivalent: sidebar file tree ---
(use-package treemacs
  :ensure t
  :bind ("C-x t t" . treemacs))

;; --- Git porcelain: Magit ---
(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

;; make magit diff filenames readable as separators
(custom-set-faces
 '(magit-diff-file-heading ((t (:foreground "#268bd2" :weight bold))))
 '(magit-diff-file-heading-highlight ((t (:foreground "#268bd2" :weight bold :background "#073642")))))

;; Show git status indicators in the gutter
(use-package diff-hl
  :ensure t
  :hook (after-init . global-diff-hl-mode)
  :hook (magit-pre-refresh  . diff-hl-magit-pre-refresh)
  :hook (magit-post-refresh . diff-hl-magit-post-refresh))

;; --- General Lisp Support ---
(use-package paredit
  :ensure t)

;; --- Clojure support ---
(use-package clojure-mode             ;; teaches Emacs Clojure's syntax
  :ensure t)

(use-package cider                    ;; REPL + evaluation, like conjure
  :ensure t)                          ;; entry point: M-x cider-jack-in

(use-package eglot
  ;; --- Clojure LSP: built-in eglot + clojure-lsp binary on PATH ---
  ;; eglot already maps clojure-mode & friends to "clojure-lsp".
  ;; Gives: clj-kondo diagnostics (flymake), gd / xref refs, eldoc,
  ;; M-x eglot-rename, M-x eglot-code-actions.
  :hook (clojure-mode . eglot-ensure))   ;; also covers cljs/cljc (derived modes)

;; Example: leader-key bindings for LSP commands (SPC as leader, normal state).
;; (evil-set-leader 'normal (kbd "SPC"))
;; (evil-define-key 'normal eglot-mode-map
;;   (kbd "<leader>lr") #'eglot-rename
;;   (kbd "<leader>la") #'eglot-code-actions)

;; Example: easier in-buffer completion than C-M-i (completion-at-point).
(setq tab-always-indent 'complete)

;; --- Scheme (Guile) Support ---
(use-package geiser-guile
  :ensure t)
(add-hook 'scheme-mode-hook           #'enable-paredit-mode)

;; --- PHP Support ---
;; (unless (package-installed-p 'php-mode)
;;   (package-refresh-contents)
;;   (package-install 'php-mode))
;; 
;; (require 'php-mode)
;; (add-hook 'php-mode-hook #'eglot-ensure)
;; 
;; (with-eval-after-load 'eglot
;;   (add-to-list 'eglot-server-programs
;;                '(php-mode . ("intelephense" "--stdio"))))

;; --- .editorconfig ---
(unless (package-installed-p 'editorconfig)
  (package-refresh-contents)
  (package-install 'editorconfig))

(editorconfig-mode 1)

;; Load nicer theme
(use-package solarized-theme
  :ensure t
  :init
  (load-theme 'solarized-dark t))

(when (display-graphic-p)
  (setq ns-command-modifier 'meta
        ns-option-modifier  'none))

;; Become Evil
(use-package evil
  :ensure t
  :init
  (setq evil-disable-insert-state-bindings t) ; insert state = plain Emacs
  :config
  (evil-mode 1)
  (evil-set-initial-state 'treemacs-mode 'emacs)) ; treemacs = plain Emacs, no evil

;; Evil mode key bindings
(define-key evil-normal-state-map (kbd "s") 'avy-goto-char-timer)
(define-key evil-normal-state-map (kbd "S") 'my-avy-insert-remote-symbol)

;; Elpher - Gemini client
(use-package elpher
  :ensure t)

;; Markdown Mode
(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
         ("C-c C-e" . markdown-do)))

;; --- YAML: built-in tree-sitter mode, no package needed ---
;; Only the grammar is downloaded + compiled (once) into tree-sitter/.
;; Pinned to v0.7.0: newer tags use grammar ABI 15, but Debian's
;; libtree-sitter (what this Emacs links against) only reads up to 14.
(require 'treesit)
(add-to-list 'treesit-language-source-alist
             '(yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml" "v0.7.0"))
(unless (treesit-language-available-p 'yaml)
  (treesit-install-language-grammar 'yaml))
(add-to-list 'auto-mode-alist '("\\.ya?ml\\'" . yaml-ts-mode))

;; Mouse: click to select windows, wheel to scroll (works in GUI and terminal)
(xterm-mouse-mode 1)                       ; no-op in GUI frames; enables mouse in tty
(mouse-wheel-mode 1)
(setq mouse-wheel-progressive-speed nil    ; constant scroll speed
      mouse-wheel-scroll-amount '(3 ((shift) . 1))
      mouse-drag-and-drop-region t)

;; Interact with host clipboard (works from Lima or OS X)
(defconst host-ssh-address "noel.rivas@192.168.5.2")

(defun my-pbcopy (beg end)
  (interactive "r")
  (if (executable-find "pbcopy")
      (call-process-region beg end "pbcopy")
    (call-process-region beg end "ssh" nil nil nil
                         host-ssh-address "pbcopy")))

(defun my-pbpaste ()
  (interactive)
  (if (executable-find "pbpaste")
      (call-process "pbpaste" nil t)
    (call-process "ssh" nil t nil host-ssh-address "pbpaste")))

;; Revert automatically on filesystem buffer changes
(global-auto-revert-mode 1)
(setq auto-revert-avoid-polling t)
(setq auto-revert-interval 0)
(add-function :after after-focus-change-function
              (lambda () (when (frame-focus-state) (auto-revert-buffers))))

;; Kill all unmodified buffers swiftly
(defun kill-matching-buffers-smart (regexp)
  (interactive "sKill buffers matching: ")
  (dolist (buf (buffer-list))
    (when (string-match regexp (buffer-name buf))
      (if (buffer-modified-p buf)
          (when (yes-or-no-p (format "Kill modified buffer %s? " (buffer-name buf)))
            (kill-buffer buf))
        (kill-buffer buf)))))

;; Terminal emulators
(use-package vterm
  :ensure t)
(evil-set-initial-state 'vterm-mode 'emacs)

(use-package ghostel
  :ensure t)
(evil-set-initial-state 'ghostel-mode 'emacs)

(dolist (mode '(vterm-mode-hook ghostel-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode -1))))

