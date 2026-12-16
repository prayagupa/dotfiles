prayagupd's yadr
------------------------
make your terminal sing


install
----------------------------

```
$ git clone https://github.com/prayagupd/dotfiles
$ cd dotfiles
$ ./bootstrap.sh
```

what terminal looks like
------------------------
![solarized dark](https://github.com/iPrayag/dotfiles/raw/master/dotfiles_prayag.png)

agent defaults
------------------------
`bootstrap.sh` installs [GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli) defaults to `~/.copilot` and backs up existing files:

- `.copilot/settings.json` starts new interactive sessions with `"defaultPermissionMode": "allow-all"`. Deny rules and enterprise policy still apply.
- `.copilot/copilot-instructions.md` contains personal instructions for every session.
- Use `copilotPrompt "..."` from `.bash_aliases` for non-interactive allow-all runs.

Keep fork updates
-------------------

```bash
git remote add upstream https://github.com/prayagupd/dotfiles
git fetch upstream
git checkout master
git merge upstream/master
```

inspiration
----------------
repeating the same shit since 2010

[VIM configuration for happy Java coding](http://www.lucianofiandesio.com/vim-configuration-for-happy-java-coding)

[the cleanest vimrc you've ever seen](https://github.com/skwp/dotfiles)
