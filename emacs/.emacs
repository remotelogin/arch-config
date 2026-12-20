;; Cleaned and improved .emacs configuration
;; ------------------------------------------------------------
;; Package System Setup
;; ------------------------------------------------------------
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Bootstrap use-package
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; ------------------------------------------------------------
;; UI / Quality of Life
;; ------------------------------------------------------------
(setq inhibit-startup-screen t)
(global-display-line-numbers-mode 1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq-default line-spacing 0.4)

;; Centering cursor
(use-package centered-cursor-mode
  :hook ((text-mode prog-mode) . centered-cursor-mode))

;; Custom theme (fish)
(load-file "~/.emacs.d/fish-theme.el")
(enable-theme 'fish)

;; Autosave directory
(unless (file-exists-p "~/autosave/")
  (make-directory "~/autosave/"))
(setq auto-save-file-name-transforms '((".*" "~/autosave/" t)))

;; clang format
(setq clang-format-style "Google")
(with-eval-after-load 'emacs-lisp-mode
  (define-key emacs-lisp-mode-map (kbd "C-c C-f") nil))
(global-set-key (kbd "C-c C-f") #'clang-format-buffer)

;; ------------------------------------------------------------
;; LSP + Completion
;; ------------------------------------------------------------
(use-package company
  :init (global-company-mode))

(setq lsp-clients-clangd-args '("--clang-tidy"))

(use-package lsp-mode
  :hook ((c++-mode . lsp)
         (c-mode   . lsp))
  :commands lsp
  :config
  (define-key lsp-mode-map (kbd "C-x C-a") #'lsp-signature-help)
  (define-key lsp-mode-map (kbd "C-x C-d") #'lsp-describe-session))

(use-package lsp-ui
  :hook (lsp-mode . lsp-ui-mode))

;; ------------------------------------------------------------
;; TypeScript / TSX
;; ------------------------------------------------------------

;; Major mode for .ts / .tsx
(use-package typescript-mode
  :mode ("\\.ts\\'" "\\.tsx\\'")
  :init
  (setq typescript-indent-level 2))

;; Optional: treat TSX as web-mode (better JSX/TSX editing)
;; If you prefer to keep .tsx in typescript-mode, remove this.
(use-package web-mode
  :mode ("\\.tsx\\'" "\\.jsx\\'")
  :init
  (setq web-mode-markup-indent-offset 2
        web-mode-code-indent-offset 2
        web-mode-css-indent-offset 2))

;; LSP integration for TypeScript/JavaScript
;; Requires: npm i -g typescript typescript-language-server
(use-package lsp-mode
  :hook ((typescript-mode . lsp)
         (web-mode        . (lambda ()
                              (when (string-match-p "\\.[jt]sx\\'" (or buffer-file-name ""))
                                (lsp))))
         (js-mode         . lsp)
         (js2-mode        . lsp))
  :config
  ;; Prefer LSP completion (company-capf)
  (setq lsp-completion-provider :capf)

  ;; TypeScript-specific LSP settings
  (setq lsp-clients-typescript-preferences
        '(:includeCompletionsForModuleExports t
          :includeCompletionsWithInsertText t))

  ;; If you don't want LSP formatting (because you use Prettier), disable it:
  ;; (setq lsp-enable-on-type-formatting nil)
  ;; (setq lsp-enable-indentation nil)
  ;; (setq lsp-enable-formatting nil)
  )

;; Prettier formatting
;; Requires: npm i -g prettier
;; If you use project-local prettier, this still works via node_modules/.bin if in PATH.
(use-package prettier-js
  :hook ((typescript-mode . prettier-js-mode)
         (web-mode        . prettier-js-mode)
         (js-mode         . prettier-js-mode)))

;; Linting (optional but recommended)
;; Requires: npm i -g eslint (or project-local)
(use-package flycheck
  :init (global-flycheck-mode))

(setq flycheck-checker 'c/c++-clang)

(use-package lsp-ui
  :after lsp-mode
  :config
  ;; Nice defaults for TS/JS (optional)
  (setq lsp-ui-doc-enable t
        lsp-ui-sideline-enable t
        lsp-ui-sideline-show-code-actions t))


;; ------------------------------------------------------------
;; PLATFORMIO
;; ------------------------------------------------------------
(use-package platformio-mode
  :hook (c++-mode . (lambda ()
                      (platformio-conditionally-enable)
                      (lsp-deferred)))
  :config
  ;; Optional: auto-open serial monitor
  ;; (setq platformio-serial-speed 115200)

  ;; Optional: keybindings
  (define-key platformio-mode-map (kbd "C-c C-b") #'platformio-build)
  (define-key platformio-mode-map (kbd "C-c C-u") #'platformio-upload)
  (define-key platformio-mode-map (kbd "C-c C-m") #'platformio-serial-monitor))

;; ------------------------------------------------------------
;; LaTeX / AUCTeX / PDF Tools
;; ------------------------------------------------------------
(use-package auctex
  :defer t)

(use-package tex
  :ensure auctex
  :config
  ;; Add LatexMk
  (add-to-list 'TeX-command-list
               '("LatexMk" "latexmk -pdf -interaction=nonstopmode %s"
                 TeX-run-TeX nil t :help "Run latexmk"))

  (setq TeX-command-default "LatexMk"
        TeX-source-correlate-mode t
        TeX-source-correlate-method 'synctex
        TeX-save-query nil
        TeX-master nil)
  
(setq TeX-show-compilation t)

;; Auto-refresh PDF buffer
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer)

  (add-hook 'LaTeX-mode-hook
            (lambda ()
              (add-hook 'after-save-hook
			(lambda ()
                          (TeX-command "LatexMk" 'TeX-master-file -1))
			nil t)))
  
  ;; PDF Tools viewer
  (setq TeX-view-program-selection '((output-pdf "PDF Tools")))
  (setq TeX-view-program-list '(("PDF Tools" TeX-pdf-tools-sync-view))))

(use-package pdf-tools
  :config
  (pdf-tools-install))


(add-hook 'LaTeX-mode-hook
          (lambda ()
            (add-hook 'after-save-hook
                      #'TeX-command-master nil t)))

;; ENGLISH SPELL CHECKER LMAO

(use-package eglot
  :ensure nil
  :config
  (add-to-list 'eglot-server-programs
               '(text-mode . ("harper-ls"))))

(add-to-list 'eglot-server-programs
             '((text-mode latex-mode tex-mode plain-tex-mode)
               . ("harper-ls" "--stdio")))


;; ------------------------------------------------------------
;; Spell Checking (Hunspell + Flyspell + LaTeX)
;; ------------------------------------------------------------

(setq ispell-program-name "hunspell")
(setq ispell-dictionary "en_US")

;; Enable Flyspell in text modes
(add-hook 'text-mode-hook #'flyspell-mode)

;; Enable Flyspell + TeX-aware checking
(add-hook 'LaTeX-mode-hook
          (lambda ()
            (flyspell-mode 1)
            (setq flyspell-generic-check-word-predicate
                  #'texmathp)))

;; Better behavior inside TeX
(setq ispell-parser 'tex)

;; Keybindings
(with-eval-after-load 'flyspell
  (define-key flyspell-mode-map (kbd "C-;")
              #'flyspell-correct-word-before-point))


;; MULTI CURSOR
(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)

;; ------------------------------------------------------------
;; Org-Mode (uses built-in version)
;; ------------------------------------------------------------
(setq org-file-apps
      '((auto-mode . emacs)
        ("\\.pdf\\'" . "evince %s")
        ("\\.x?html?\\'" . "firefox %s")))

;; ------------------------------------------------------------
;; Keybindings
;; ------------------------------------------------------------
(global-set-key (kbd "C-x t") #'lsp-clangd-find-other-file)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(auctex centered-cursor-mode clang-format company dap-mode flycheck
	    groovy-mode kotlin-mode lsp-java lsp-ui multiple-cursors
	    pdf-tools platformio-mode prettier-js typescript-mode
	    web-mode yasnippet)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
(load "~/.emacs.d/copyright-banner.el")
(load "~/.emacs.d/java-gradle.el")

;; Strip the leading `+' from every line in the region (or whole buffer).
(defun diff-strip-plus ()
  (interactive)
  (save-restriction
    (when (use-region-p)
      (narrow-to-region (region-beginning) (region-end)))
    (replace-regexp "^[+]" "" nil (point-min) (point-max))))

(global-set-key (kbd "C-c d") 'diff-strip-plus)
