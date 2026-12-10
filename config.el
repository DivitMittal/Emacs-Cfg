;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "YourName")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-unicode-font' -- for unicode glyphs
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setq doom-font (font-spec :family "CaskaydiaCove NFM" :size 12 :weight 'semi-light) doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-ayu-dark)

;; Let the terminal's own (possibly translucent) background show through
;; instead of painting the theme's background colour over it.
(defun +tty-transparent-bg-h (&optional frame)
  (unless (display-graphic-p frame)
    (set-face-background 'default "unspecified-bg" frame)))
(add-hook 'doom-load-theme-hook #'+tty-transparent-bg-h)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org")

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading extenal *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented

;; Set bash as the default shell for emacs commands
(setq shell-file-name (executable-find "bash"))

;; Formatting parity with NvChad's conform setup
(setq +format-with-lsp nil
      +format-preserve-indentation t)

(use-package! apheleia
  :config
  ;; Extend formatter set to cover the same spread as conform.nvim
  (setf (alist-get 'alejandra apheleia-formatters) '("alejandra")
        (alist-get 'kdlfmt apheleia-formatters) '("kdlfmt" "-")
        (alist-get 'ormolu apheleia-formatters) '("ormolu")
        (alist-get 'cabal-fmt apheleia-formatters) '("cabal-fmt")
        (alist-get 'swift-format apheleia-formatters) '("swift-format" "-"))
  (dolist (entry '((nix-mode . alejandra)
                   (json-mode . prettier)
                   (js-mode . prettier)
                   (js-ts-mode . prettier)
                   (typescript-mode . prettier)
                   (tsx-ts-mode . prettier)
                   (css-mode . prettier)
                   (html-mode . prettier)
                   (yaml-mode . prettier)
                   (python-mode . black)
                   (lua-mode . stylua)
                   (c-mode . clang-format)
                   (c++-mode . clang-format)
                   (sh-mode . shfmt)
                   (bash-ts-mode . shfmt)
                   (fish-mode . fish-indent)
                   (haskell-mode . ormolu)
                   (cabal-mode . cabal-fmt)
                   (kdl-mode . kdlfmt)
                   (swift-mode . swift-format)))
    (setf (alist-get (car entry) apheleia-mode-alist) (cdr entry)))
  (apheleia-global-mode +1))

;; Indent detection akin to guess-indent.nvim
(use-package! dtrt-indent
  :hook (prog-mode . dtrt-indent-mode)
  :config (setq dtrt-indent-verbosity 0))

;; LSP UI to mirror lspsaga/trouble experience
(use-package! lsp-ui
  :after lsp-mode
  :hook (lsp-mode . lsp-ui-mode)
  :config
  (setq lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-delay 0.1
        lsp-ui-peek-enable t
        lsp-ui-sideline-enable t))

(use-package! consult-lsp
  :after lsp-mode)

;; Avy jump as a lightweight flash.nvim analogue
(after! evil
  (map! :leader
        :desc "Avy jump" "<return>" #'avy-goto-char-timer))

;; Dirvish + dired-subtree to mirror yazi.nvim
(use-package! dirvish
  :init (dirvish-override-dired-mode)
  :config
  (map! :leader
        :desc "Dirvish" "-" #'dirvish)
  (setq dirvish-mode-line-height 18))

(use-package! dired-subtree
  :after dired
  :config (map! :after dired :map dired-mode-map
                :desc "Toggle subtree" "TAB" #'dired-subtree-toggle))

;; Notes/PKM inspired by zk.nvim
(use-package! denote
  :init (setq denote-directory (expand-file-name "notes" org-directory))
  :config
  (map! :leader
        (:prefix ("n" . "notes")
         :desc "New note" "n" #'denote
         :desc "Search notes" "s" #'denote-find-file
         :desc "Link note" "l" #'denote-link
         :desc "Backlinks" "b" #'denote-link-add-links)))

;; Copilot parity with copilot.lua
(defun +copilot-buffer-small-p ()
  (< (buffer-size) 300000))

(use-package! copilot
  :hook (prog-mode . copilot-mode)
  :config
  (setq copilot-max-char 300000
        copilot-enable-predicates '(+copilot-buffer-small-p)
        copilot-disable-predicates
        (list (lambda () (or (derived-mode-p 'text-mode 'org-mode 'markdown-mode))))
        copilot-idle-delay 0.2)
  (map! :leader
        (:prefix ("C" . "copilot")
         :desc "Accept completion" "a" #'copilot-accept-completion
         :desc "Accept word" "w" #'copilot-accept-completion-by-word
         :desc "Accept line" "l" #'copilot-accept-completion-by-line
         :desc "Next suggestion" "n" #'copilot-next-completion
         :desc "Prev suggestion" "p" #'copilot-previous-completion)))
