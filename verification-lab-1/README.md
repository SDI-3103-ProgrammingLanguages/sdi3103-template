# Verification Lab 1

These are the files for Assignment 4B. The directions are on the assignment page in Canvas.

Open a terminal in your Codespace and run these commands in order:

```bash
cd verification-lab-1
npm install
npx tsc --noEmit -p .
npx tsc --noEmit -p . --strict
npx eslint fleetdesk.ts
```

`npm install` takes about a minute and downloads the two tools. If the first `tsc` command prints nothing, it found nothing to report. That is a result too, so write it in your report.

Do not change `fleetdesk.ts`. In this lab you are measuring the tools, not repairing the code.
