# Emacs Configuration

This is my updated Emacs configuration for 2026. I have not quite declared
Emacs Bankruptcy, but I have taken a lot of loans from other configuration
repositories. I am currently modernising most of the items I previously had
set via custom-set-variables. It seems that customisation has gone out in
favour of declarative use-package forms.

I don't have enough to say to attempt a literate configuration, so here are
some high level goals.

## Emacs Version

This configuration was mostly migrated around Emacs 27.2. I currently use
Emacs 29 and have no intention to maintain backwards compatibility. It at
least requires package, use-package and theme.

I also run Emacs in daemon mode and use clients to connect to the server.

The major modes and functionality tweaks are:

- **Evil Mode** is enabled globally for vim navigation and selection.
- **Magit** Emacs based git client
- **Org Mode** organiser, note taking, planning
- **Darkroom** distraction free writing mode

## Appearance

- **Solarized Theme** I tend to flip back and forth between light and dark
  mode, but I always like Solarized colours.
- **Font** Iosevka SS07 (The Monaco variant) and Iosevka Etoile for variable
  pitch.
- **Rainbow Mode** Show colour previews, hooked to prog-modes.
- **Rainbow Parens** Color parentheses and other brackets according to scope
  depth.
- **Form Feed** Show '^L' page break characters as a horizontal rule.
- **Git Gutter** Display git staging info in the Emacs gutter.

Fill column is set to 78 to give a couple of characters breathing room before
hitting the goal of 80. Comment fill column is slightly narrower at 72. This
is not for punch-card nostalgia, simply for readability. Books have an average
of 55-65 characters per line for a reason.

## Sub-directories

- **lisp/** Version controlled Emacs scripts.
- **site-lisp/** Ignored/private Emacs scripts.
- **org/** Any Org Mode related config or cache files.
- **bak/** Backup and auto-save files.
