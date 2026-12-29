;;; -*- lexical-binding: t -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(column-number-mode t)
 '(custom-enabled-themes nil)
 '(custom-safe-themes
   '("95b51aab1acd95ebcc7f47a60dd02d1a6b4b2c4aa68027b6d4138c2f70c583ae" default))
 '(desktop-save-mode t)
 '(indicate-buffer-boundaries 'right)
 '(package-selected-packages
   '(glsl-mode clang-format adoc-mode afternoon-theme cmake-mode company consult consult-company consult-eglot consult-flycheck d-mode dune dune-format editorconfig evil evil-collection gnuplot iceberg-theme imenu-list kuronami-theme laguna-theme magit markdown-mode meson-mode metalheart-theme northcode-theme ocaml-eglot rust-mode starlit-theme tomorrow-night-deepblue-theme tuareg urgrep wgrep which-key))
 '(safe-local-variable-values
   '((eval let
	   ((root
	     (locate-dominating-file default-directory ".dir-locals.el")))
	   (setq-local compile-command
		       (format "ninja -C %s_build" root)))))
 '(size-indication-mode t)
 '(tool-bar-mode nil))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Google Sans Code" :foundry "GOOG" :slant normal :weight regular :height 151 :width normal)))))

(global-set-key (kbd "C-c l") #'org-store-link)
(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)

(setq evil-want-keybinding nil)
(setq evil-search-module 'evil-search)
(require 'evil)
(evil-mode 1)

(add-hook 'd-mode-hook 'eglot-ensure)
(add-hook 'rust-mode-hook 'eglot-ensure)
; make _ (underscore) be part of word
(setq evil-symbol-word-search t)
(add-hook 'prog-mode-hook #'(lambda () (modify-syntax-entry ?_ "w")))

;;(add-hook 'c-mode-hook #'(lambda () (modify-syntax-entry ?_ "w")))
;;(add-hook 'd-mode-hook #'(lambda () (modify-syntax-entry ?_ "w")))
;;(add-hook 'python-mode-hook #'(lambda () (modify-syntax-entry ?_ "w")))

(require 'eglot)
(setq project-vc-extra-root-markers '("Cargo.toml" "dub.json" "dub.sdl" "meson.build" "dune-project"))
;(setq eglot-server-programs ())
(add-to-list 'eglot-server-programs `(d-mode . ("serve-d")))

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; Comment/uncomment this line to enable MELPA Stable if desired.  See `package-archive-priorities`
;; and `package-pinned-packages`. Most users will not need or want to do this.
;;(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/") t)
(package-initialize)

(add-hook 'after-init-hook 'global-company-mode)

(require 'ansi-color)
(add-hook 'compilation-filter-hook 'ansi-color-compilation-filter)

(editorconfig-mode 1)


;; (add-hook 'c-mode-hook
;;           (lambda ()
;;             (evil-local-set-key 'normal (kbd "M-o") 'ff-find-related-file)))

(add-hook 'c-mode-hook
          (lambda ()
            (evil-local-set-key 'normal (kbd "M-o")
                                (lambda ()
                                  (interactive)
                                  (ff-find-related-file nil t)))))

(add-hook 'c-mode-hook 'eglot-ensure)

(evil-collection-init)


; ocaml ocp-indent
;(add-to-list 'load-path (substitute-in-file-name "$HOME/.opam/default/share/emacs/site-lisp"))
;(require 'ocp-indent)
(use-package tuareg
  :ensure t
  :mode (("\\.ocamlinit\\'" . tuareg-mode)))
(use-package ocaml-eglot
  :ensure t
  :after tuareg
  :hook
  (tuareg-mode . ocaml-eglot)
  (ocaml-eglot . eglot-ensure))

(add-hook 'tuareg-mode-hook
          (lambda ()
            (evil-local-set-key 'normal (kbd "M-o") 'tuareg-find-alternate-file)))

(global-auto-revert-mode t)
(recentf-mode 1)
(setq recentf-max-saved-items 50)

; ---
(defun copy-current-file-path ()
  "Copy the current buffer's full file path to the clipboard."
  (interactive)
  (if buffer-file-name
      (progn
        (kill-new (expand-file-name buffer-file-name))
        (message "Copied: %s" (expand-file-name buffer-file-name)))
    (user-error "Current buffer is not visiting a file")))

(global-set-key (kbd "C-c p") #'copy-current-file-path)

; disable ~ files
(setq make-backup-files nil)

; -- d module string generation

(defun my-d-insert-module-decl ()
  "Insert the D module declaration at point based on file path relative to 'source/'."
  (interactive)
  (let* ((file (buffer-file-name))
         (mod-name
          (if (not file)
              "unnamed"
            (let* ((true-path (file-truename file))
                   (dir (file-name-directory true-path))
                   (base (file-name-base true-path))
                   (source-root nil)
                   (curr dir))
              ;; Traverse upwards to locate a parent directory named "source"
              (while (and curr
                          (not (string-equal curr (directory-file-name curr)))
                          (not source-root))
                (if (string-equal (file-name-nondirectory (directory-file-name curr)) "source")
                    (setq source-root curr)
                  (let ((parent (file-name-directory (directory-file-name curr))))
                    (setq curr (if (string-equal parent curr) nil parent)))))
              ;; Construct module dot-path or fallback to base filename
              (if (not source-root)
                  base
                (let* ((rel-path (file-relative-name true-path source-root))
                       (without-ext (file-name-sans-extension rel-path))
                       (parts (split-string without-ext "[/\\]+" t)))
                  (mapconcat #'identity parts ".")))))))
    (insert (format "module %s;\n" mod-name))))

(with-eval-after-load 'd-mode
  (define-key d-mode-map (kbd "C-c m d m") #'my-d-insert-module-decl))

;; run as server
(require 'server)
(unless (server-running-p)
  (server-start))

;; snippets
(require 'yasnippet)
(yas-reload-all)
;; Enable for both traditional and tree-sitter C++ modes.
(add-hook 'c++-mode-hook #'yas-minor-mode)
(add-hook 'c++-ts-mode-hook #'yas-minor-mode)

;; Leave ordinary TAB behavior alone outside active snippets.
(define-key yas-minor-mode-map (kbd "TAB") nil)
(define-key yas-minor-mode-map (kbd "<tab>") nil)

;; Explicit manual triggers.
(define-key yas-minor-mode-map (kbd "C-c s") #'yas-insert-snippet)
(define-key yas-minor-mode-map (kbd "C-c e") #'yas-expand)

(dolist (mode '(c++-mode c++-ts-mode))
  (yas-define-snippets
   mode
   '(("once" "#pragma once\n$0" "pragma once")
     ("if" "if (${1:condition})\n{\n    $0\n}" "if block")
     ("else" "else\n{\n    $0\n}" "else block")
     ("class" "class ${1:name} final\n{\npublic:\n    $0\n};" "class")
     ("struct" "struct ${1:name}\n{\n    $0\n};" "struct")

     )))

;; end of snippets

(unless (package-installed-p 'odin-mode)
  (package-vc-install "https://github.com/mattt-b/odin-mode"))

(use-package odin-mode
  :mode ("\\.odin\\'" . odin-mode))

(add-to-list 'eglot-server-programs '(odin-mode . ("ols")))
(add-hook 'odin-mode-hook 'eglot-ensure)
(add-hook 'odin-mode-hook
          (lambda ()
            (setq-local compile-command "odin build -error-pos-style:unix .")))
