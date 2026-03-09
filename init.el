;;; init.el --- Emacs Configuration         -*- lexical-binding: t; -*-

;; Copyright (C) Stu Hacking <stuhacking@gmail.com>

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Code:
(defconst emacs-start-time (current-time))
(setq user-full-name "Stu Hacking"
      user-mail-address "stuhacking@gmail.com")

;; Package Management:
(require 'package)
(require 'use-package)
(setq package-archives
      '(("gnu"          . "https://elpa.gnu.org/packages/")
        ("nongnu"       . "https://elpa.gnu.org/nongnu/")
        ("melpa-stable" . "https://stable.melpa.org/packages/")
        ("melpa"        . "https://melpa.org/packages/")))
(setq package-archive-priorities
      '(("gnu"          . 30)
        ("nongnu"       . 20)
        ("melpa-stable" . 10)
        ("melpa"        . 5)))

(setq package-enable-at-startup nil)
(package-initialize)


;;; Startup:
(defvar file-name-handler-alist-old file-name-handler-alist)

(setq file-name-handler-alist nil
      message-log-max 16384
      gc-cons-threshold 402653184
      gc-cons-percentage 0.6
      auto-window-vscroll nil)

(add-hook 'after-init-hook
          `(lambda ()
             (setq file-name-handler-alist file-name-handler-alist-old
                   gc-cons-threshold 800000
                   gc-cons-percentage 0.1)
             (garbage-collect)) t)

;; Hack for proper focus behaviour on closing a client.
(defadvice server-switch-buffer (around test activate)
  (when (ad-get-arg 0)
    ad-do-it))

;;; Functions:

(eval-and-compile
  (defun user-path (path)
    (expand-file-name path "~"))

  (defun emacs-path (path)
    (expand-file-name path user-emacs-directory))

  (defun find-init ()
    (interactive)
    (find-file (emacs-path "init.el"))))


;;; Environment:
(eval-and-compile
  (setq load-path
        (append (delete-dups load-path)
                '("~/.emacs.d/lisp/")))

  (require 'use-package)

  ;; Legacy Customizations file.
  ;; This file is where 'custom-set-variables' and 'custom-set-faces'
  ;; will be saved, but many of those defaults should be moved either to the
  ;; relevant package config or theme specific customization.
  (load (emacs-path "lisp/settings")))

;;; Emacs Global Behaviour:

;; Backing up and auto-save
(setq auto-save-file-name-transforms '((".*" "~/.emacs.d/sav/" t)))

(setq backup-directory-alist '(("." . "~/.emacs.d/sav/"))
      backup-by-copying t
      delete-old-versions t
      kept-new-versions 3
      kept-old-versions 1
      version-control t)


;; Global IDO Search/Open.
(setq ido-create-new-buffer 'always)
(setq ido-enable-flex-matching t)
(setq ido-everywhere t)
(ido-mode 1)

;; Global Vim Emulation
(use-package evil
  :ensure t
  :init
  (setq evil-want-keybinding nil)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :ensure t
  :config
  (evil-collection-init))


;;; Appearance:

(defun init/set-frame-faces ()
  (set-face-attribute 'default nil
                      :font (font-spec :family "IosevkaSS07"
                                       :size 13.0)))

(if (daemonp)
    (add-hook 'after-make-frame-functions
              (lambda (frame)
                (with-selected-frame frame
                  (init/set-frame-faces))))
  (init/set-frame-faces))

(use-package solarized-theme
  :ensure t
  :init
  (setq init/active-theme 'solarized-dark)
  (setq x-underline-at-descent-line t)
  (setq solarized-distinct-fringe-background t)
  (setq solarized-use-variable-pitch nil)
  (setq solarized-high-contrast-mode-line t)
  (setq solarized-highlight-numbers t)
  (setq solarized-use-less-bold t)
  (setq solarized-use-more-italic t)
  (setq solarized-emphasize-indicators nil)
  (setq solarized-scale-org-headlines t)
  (setq solarized-scale-markdown-headlines t)
  ;; Avoid all font-size changes
  (setq solarized-height-minus-1 0.9)
  (setq solarized-height-plus-1 1.0)
  (setq solarized-height-plus-2 1.0)
  (setq solarized-height-plus-3 1.1)
  (setq solarized-height-plus-4 1.2)

  (load-theme init/active-theme t)

  (custom-theme-set-faces
   init/active-theme
   '(show-paren-match ((t (:weight bold))))
   '(font-lock-doc-face
     ((t (:foreground nil :inherit font-lock-comment-face))))))

(use-package diminish
  :ensure t
  :config
  (diminish 'abbrev-mode)
  (diminish 'eldoc-mode))

(use-package form-feed
  :ensure t
  :config (global-form-feed-mode))

(use-package ws-butler
  :ensure t
  :hook (prog-mode . ws-butler-mode))

;; Show colour previews in programming modes:
(use-package rainbow-mode
  :ensure t
  :hook prog-mode
  :config
  (diminish 'rainbow-mode))


;;; Org-Mode:

(use-package org
  :ensure nil
  :config
  (setq org-directory (emacs-path "org/")
        org-html-doctype "html5"
        org-log-done 'time
        org-pretty-entities nil
        org-src-tab-acts-natively t
        org-startup-folded 'nil)

  ;; Org-Babel
  (setq org-babel-clojure-backend 'cider
        org-confirm-babel-evaluate t)

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((lisp . t)
     (emacs-lisp . t)
     (C . t)
     (perl . t)
     (shell . t)
     (python . t)
     (clojure . t))))

(use-package org-bullets
  :hook ((org-mode) . org-bullets-mode))


(defun init/project-plan-file ()
  (unless (project-current)
    (error "Not in a project"))
  (let ((root-dir (project-root (project-current))))
    (format "%s%s" root-dir "plan.org")))

(use-package org-agenda
  :ensure nil
  :after org
  :bind ("C-c a" . org-agenda)
  :config
  (setq org-agenda-files (emacs-path "org/agenda")))

(use-package org-capture
  :ensure nil
  :after org
  :bind ("C-c c" . org-capture)
  :config
  (setq org-default-notes-file (emacs-path "org/notes.org")
        org-default-tasks-file (emacs-path "org/tasks.org"))
  ;; Capture templates
  (setq org-capture-templates
        `(("n" "Note"
           entry
           (file+headline ,org-default-notes-file "Notes")
           "* %U %?\n\n%i\n%a")

          ;; General task not linked to any project.
          ("t" "Task"
           entry
           (file+headline ,org-default-tasks-file "Tasks")
           "** TODO %^{Title}\n\nSource: %a\n\n%?")

          ;; Find the plan.org file for a projectile context and insert an
          ;; issue. (Assumes there's a 'Tasks' section.)
          ("i" "Item"
           entry
           (file+headline
            #'init/project-plan-file "Tasks")
           "** TODO %^{Title}\nSource: %a\n\n%?")

          ;; Find the plan.org file for a projectile context and insert an
          ;; issue. (Assumes there's a 'Bugs' section.)
          ("b" "Bug"
           entry
           (file+headline
            #'init/project-plan-file "Bugs")
           "** TODO %^{Title}\nSource: %a\n\n%?")

          ;; Journal entry
          ("j" "Journal"
           entry
           (file+datetree ,(emacs-path "org/journal.org"))
           "* %?")))

  (setq org-capture-templates-contexts
        '(("i" ((lambda () (and (projectile-mode)
                                (projectile-project-p))))))))


(use-package markdown-mode
  :ensure t
  :mode "\\.md\\'"
  :custom
  (markdown-asymmetric-header t)
  (markdown-enable-highlighting-syntax t) ; ==highlight==
  (markdown-enable-html t)
  (markdown-enable-math t)
  (markdown-fontify-code-blocks-natively t)
  (markdown-bold-underscore nil) ; **bold**
  (markdown-italic-underscore t) ; _italic_
  (markdown-list-indent-width 2))

(use-package yasnippet
  :ensure t
  :hook ((text-mode prog-mode org-mode) . yas-minor-mode-on)
  :config
  (setq yas-snippet-dirs (list (emacs-path "yas/")))
  (yas-reload-all))


;; Programming modes standard preferences:
(use-package magit
  :ensure t
  :commands (magit-status magit-blame magit-log-buffer-file magit-log-all)
  :bind (("<f11>" . magit-status)))

(use-package magit-filenotify :ensure t :after magit)
(use-package magit-extras)

(use-package git-gutter
  :ensure t
  :init (global-git-gutter-mode +1)
  :config
  (diminish 'git-gutter-mode "△"))


;; Enable spell checking
(use-package flyspell
  :ensure nil
  :hook ((text-mode . flyspell-mode)
         (prog-mode . flyspell-prog-mode))
  :config
  (diminish 'flyspell-mode "Ⓢ")
  (diminish 'flyspell-prog-mode "ⓢ"))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode)
  :config
  (diminish 'rainbow-delimiters-mode))

;; Paredit ought to be enabled for any lisp-like mode, but might become a
;; nuisance in minibuffer commands.
(use-package paredit
  :ensure t
  :hook ((emacs-lisp-mode . paredit-mode)
         (lisp-interaction-mode . paredit-mode)
         (ielm-mode . paredit-mode)
         (lisp-mode . paredit-mode)
         (eval-expression-minibuffer-setup . paredit-mode)
         (clojure-mode . paredit-mode))
  :config
  (diminish 'paredit-mode "♎"))

;; SLIME:
(use-package slime
  :commands slime
  :init
  (load (expand-file-name "~/dev/lisp/ql/slime-helper.el"))
  (setq inferior-lisp-program "sbcl"
        slime-compile-file-options '(:fasl-directory "~/dev/tmp/slime-fasl/")
        slime-contribs '(slime-fancy
                         slime-scratch
                         slime-banner
                         slime-autodoc))

  :preface
  (defun slime-description-fontify ()
    "Fontify sections of SLIME description."
    (with-current-buffer "*slime-description*"
      (highlight-regexp
       (concat "^Function:\\|"
               "^Macro-function:\\|"
               "^Its associated name.+?) is\\|"
               "^The .+'s arguments are:\\|"
               "^Documentation:$\\|"
               "^Its.+\\(is\\|are\\):\\|"
               "^On.+it was compiled from:$")
       'hi-green-b)))

  (defadvice slime-show-description (after slime-description-fontify activate)
    "Fontify sections of SLIME Description."
    (slime-description-fontify)))

(use-package clojure-mode
  :ensure t
  :config
  (define-clojure-indent
    (returning 1)
    (testing-dynamic 1)
    (testing-print 1)))

(use-package cider
  :ensure t
  :config
  (setq nrepl-log-messages t))

(use-package yaml-mode
  :ensure t)

(use-package darkroom
  :bind (("<f12>" . darkroom-tentative-mode)))


;; Uncategorised hooks:
(add-hook 'text-mode-hook
          #'(lambda ()
              (setq show-trailing-whitespace t)))
(add-hook 'prog-mode-hook
          #'(lambda ()
              (setq show-trailing-whitespace t)))

(add-hook 'projectile-mode-hook
          #'(lambda ()
              (define-key projectile-mode-map (kbd "M-p") 'projectile-command-map)))


;; Global Key bindings (Note: Avoid interfering with evil-mode)
(global-set-key (kbd "<C-tab>") 'hippie-expand)
(global-set-key (kbd "M-#") 'goto-line)
(global-set-key (kbd "M-]") 'xref-find-definitions-other-window)
(global-set-key (kbd "M-[") 'xref-pop-marker-stack)
(global-set-key (kbd "C-/") 'isearch-forward)
(global-set-key (kbd "C-?") 'isearch-forward-regexp)
(global-set-key (kbd "C-*") 'highlight-symbol-at-point)



;;;; init.el ends here.
