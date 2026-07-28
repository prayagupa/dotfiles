;;; init.el --- Personal Emacs configuration -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      initial-scratch-message nil
      make-backup-files nil
      ring-bell-function #'ignore
      use-short-answers t)

(setq-default indent-tabs-mode nil
              tab-width 4)

(menu-bar-mode -1)
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))

(column-number-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(global-auto-revert-mode 1)
(global-display-line-numbers-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(show-paren-mode 1)

(require 'package)
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))
(package-initialize)

(if (custom-theme-p 'modus-vivendi)
    (load-theme 'modus-vivendi t)
  (load-theme 'wombat t))

(provide 'init)
;;; init.el ends here