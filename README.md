# isaac-zsh-theme

An [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) theme based on
[bira](https://github.com/ohmyzsh/ohmyzsh/blob/master/themes/bira.zsh-theme).

```
╭─isaac ~/code/app (+main*)
╰─$ pytest                                   1 ↵ (~/code/app/.venv)
```

- **Left:** user, directory, node/ruby/java versions (when those plugins are
  active), and the git branch. `+` means unstaged or untracked changes, `*`
  means staged changes.
- **Right:** the last exit code if it wasn't 0, then the full path of the active
  virtualenv.

## The right side shrinks as you type

When the line you're typing reaches the right prompt, the prompt gets shorter
instead of disappearing, and grows back if you delete text:

```
1 ↵ (~/code/app/.venv)    everything fits
(~/code/app/.venv)        drop the exit code
(.../app/.venv)           drop leading directories, one at a time
(.../.venv)
                          no room left
```

A directory is only replaced by `...` when that makes the path shorter.

## Install

```sh
git clone https://github.com/cissna/isaac-zsh-theme.git
ln -s "$PWD/isaac-zsh-theme/isaac.zsh-theme" ~/.oh-my-zsh/custom/themes/
```

Then set `ZSH_THEME="isaac"` in your `.zshrc` and open a new terminal.

## License

MIT, same as oh-my-zsh. See [LICENSE](LICENSE).
