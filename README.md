# SDI 3103: Programming Languages, Course Sandbox

This repository is your workbench for the course. It comes with all nine
languages we will use already installed, so you never have to install a
compiler on your own laptop.

Your first task is at the bottom of this page, under **Setup Check**.

---

## Three words you will see a lot

**Codespace**: a computer that runs in the cloud, that you use through your web
browser. It looks and behaves like the VS Code editor running on your own
machine, but nothing is actually installed on your machine. GitHub gives you a
budget of free hours to run one.

**Devcontainer**: a recipe file that tells the Codespace what to install. It
lives in the `.devcontainer/` folder here. Because the recipe is checked into
this repository, every student in this course gets the exact same setup. When
your code works in your Codespace, it will work in mine. That is the whole
point, and it is why "it worked on my computer" is not something you will need
to say in this course.

**Commit**: a saved snapshot of your work, with a short note attached
describing what you changed. Committing is not the same as saving a file.
Saving updates the file on disk; committing records a checkpoint in the
project's history that you can return to later. Pushing then sends those
checkpoints up to your own repository on GitHub.

---

## Getting started

### 1. Make your own copy, then open your Codespace

If you are looking at the course template, click **Use this template**, then
**Create a new repository**. Choose **Private**, so that only you can see your
work. Do everything else in this file in your own copy, not in the template.

On your copy's page on GitHub, click the green **Code** button, choose the
**Codespaces** tab, and click **Create codespace on main**.

**The first launch takes a few minutes, and that is normal.** It is building
your machine from scratch and installing nine toolchains. Measured on the free
2-core machine it takes about **4 to 5 minutes**; allow longer on slow wifi.
GitHub shows a scrolling build log while it works. As long as that log is still
moving, it is not stuck. Later launches take seconds.

You will know it is finished when the log prints:

```
==> post-create complete. Run 'bash verify_setup.sh' to check your setup.
```

> **Heads up:** a Codespace stops itself after **30 minutes** of you not
> touching it. This is a good thing, because it protects your free hours. Your files
> are not lost when it stops. You just click to start it again.

### 2. Check that everything installed

In the terminal panel at the bottom of your Codespace, type:

```bash
bash verify_setup.sh
```

This runs **twelve checks** and prints `OK` or `FAIL` for each one, along with
the version it found. The last line is the one that matters:

```
SETUP CHECK: PASS 12/12
```

If you see that, everything works. Take one screenshot of the terminal that
shows the twelve checks and that last line. You will upload it in Canvas.

If any line says `FAIL`, read what it says. It will tell you which tool is
missing. First, wait a moment and run it again; if the build was still
finishing, a check can fail for a few seconds and then pass. If it still fails,
open the command palette with `Ctrl+Shift+P` (`Cmd+Shift+P` on a Mac), type
"Rebuild Container", and press Enter. If it fails after that, send the output to
your instructor through Canvas Inbox. Do not keep rebuilding. A rebuild
takes about as long as the first launch did, and it will not fix a real problem.

### 3. Run all nine languages

```bash
bash hello/run_all.sh
```

This compiles and runs one tiny program in each of the nine languages. You
should see nine greetings and then:

```
RUN ALL: PASS 9/9
```

The programs in `hello/` are deliberately boring. They exist to prove the
toolchain works, not to teach you anything yet.

---

## Saving your work

You will do this all through the course, so try it once now.

```bash
# Your Codespace already knows who you are. GitHub sets up git with the name
# and email from your profile, so there is nothing to configure.

# 1. Make a change. For example, add a line to this file:
echo "" >> README.md
echo "Worked on by: Your Name" >> README.md

# 2. Stage it. Staging marks which files go into the snapshot.
git add README.md

# 3. Take the snapshot, with a note describing it.
git commit -m "Add my name to the README"

# 4. Send it to GitHub.
git push
```

Reload your repository page on GitHub and your change will be there.

If you would rather click than type, the **Source Control** panel in the left
sidebar of VS Code does all of this with buttons. Either way is fine, but check
what you are staging. Do not commit compiled programs; only commit source files.

---

## The nine languages

Run these from inside the `hello/` folder. Type `cd hello` first.

| Language   | File          | Run it with                                  |
|------------|---------------|----------------------------------------------|
| Python     | `hello.py`    | `python3 hello.py`                           |
| Java       | `Hello.java`  | `java Hello.java`                            |
| Elixir     | `hello.exs`   | `elixir hello.exs`                           |
| JavaScript | `hello.js`    | `node hello.js`                              |
| TypeScript | `hello.ts`    | `tsc hello.ts --outDir build && node build/hello.js` |
| C          | `hello.c`     | `gcc hello.c -o hello_c && ./hello_c`        |
| Go         | `hello.go`    | `go run hello.go`                            |
| Rust       | `hello.rs`    | `rustc hello.rs -o hello_rs && ./hello_rs`   |
| SQL        | `hello.sql`   | `sqlite3 :memory: < hello.sql`               |

Two things worth noticing, because they are the subject of the whole course:
Python, JavaScript, Elixir and SQL run straight from source, while C, Rust and
Java turn into something else first. Go and TypeScript hide that step inside a
single command. The course will show you why that difference matters.

---

## What else is in here

`verification-lab-1/` holds the files for Verification Lab 1 in Module 4. Leave
it alone until then.

---

## Setup Check

Your first assignment is to show that your Codespace works. The directions, the
points, and the due date are on the Setup Check page in Canvas. You will need
the screenshot from step 2.

---

## Working on your own laptop instead

You are welcome to install these nine toolchains locally and work there. Plenty
of people prefer it, and you will learn something doing it.

If git does not know who you are on your own machine, set it once:

```bash
git config --global user.name "Your Name"
# Use the noreply address shown at https://github.com/settings/emails
git config --global user.email "12345678+yourusername@users.noreply.github.com"
```

Using that noreply address instead of a personal one avoids two common
problems: GitHub refusing the push because it would publish a private email,
and commits that do not get linked to your GitHub profile.

Be aware that working locally is **self-supported**: I am not able to debug nine
local toolchain installs across many different machines. The
Codespace defined here is the grading reference. If your code runs there, it
counts. If it runs only on your laptop, it does not.
