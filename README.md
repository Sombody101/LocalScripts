# LocalScripts - a weird toolkit tailored to barely fit my needs, and expose vulnerabilities while doing so

Should you use this? Absolutely not. 

Do I have any way to stop you besides making this repo private and making my routine harder? Nope.

## Installation
Clone the repo, then run the installer script.
```bash
$ cd
$ git clone https://github.com/sombody101/localscripts.git
$ bash ./localscripts/install.sh
```

The script will automatically install tooling binaries, link itself to your `.bashrc` file, and prompt to install other utilities.

## "What is the purpose of 'BashExt'"

The "bashext" directory used to be stored on a micro SD card. That's where I kept all my projects. _All of them_. I had no idea how to use Git, and didn't want to start learning. So, the card was my repository manager, just without version control and the horrifying risk of losing everything if a 4x5mm card broke or went missing.

This project is very old. I started it on a school owned chromebook in 2020, via the "Linux Sandbox" feature. It was a bitch to use, especially since our district forced the laptops to fully shut down when the lid was closed to conserve battery, but since there was no other option for me at the time, it forced me to learn.

It wasn't until 2022-2023 that I finally started to learn Git, and synced everything to Github. I included "BashExt" as a submodule in what is now the LocalScripts project. But my copy of BashExt was still stored on a drive. It wasn't until early 2024 that I finally merged the two into a single repo.

TL;DR: Dumb kid = dumb project layout. Compounds with time.