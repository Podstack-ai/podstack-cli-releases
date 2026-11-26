#!/usr/bin/env node
"use strict";

const { spawn } = require("child_process");
const fs = require("fs");
const https = require("https");
const os = require("os");
const path = require("path");

const VERSION = "1.1.0";
const TAG = "v" + VERSION;

function platform() {
  const arch = process.arch === "x64" ? "amd64" : process.arch === "arm64" ? "arm64" : "";
  const goos = process.platform === "win32" ? "windows" : process.platform === "darwin" ? "darwin" : process.platform === "linux" ? "linux" : "";
  if (!arch || !goos) {
    throw new Error("unsupported platform " + process.platform + "/" + process.arch);
  }
  const ext = goos === "windows" ? "zip" : "tar.gz";
  return { goos, arch, ext, bin: goos === "windows" ? "podstack.exe" : "podstack" };
}

function download(url, dest) {
  return new Promise((resolve, reject) => {
    const file = fs.createWriteStream(dest);
    https.get(url, { headers: { "user-agent": "podstack-mcp" } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        file.close();
        fs.unlink(dest, () => {});
        download(res.headers.location, dest).then(resolve, reject);
        return;
      }
      if (res.statusCode !== 200) {
        reject(new Error("download failed: HTTP " + res.statusCode));
        res.resume();
        return;
      }
      res.pipe(file);
      file.on("finish", () => file.close(resolve));
    }).on("error", reject);
  });
}

function extract(archive, dir, ext) {
  return new Promise((resolve, reject) => {
    const cmd = ext === "zip" ? "unzip" : "tar";
    const args = ext === "zip" ? ["-o", archive, "-d", dir] : ["-xzf", archive, "-C", dir];
    const child = spawn(cmd, args, { stdio: ["ignore", "inherit", "inherit"] });
    child.on("error", reject);
    child.on("exit", (code) => (code === 0 ? resolve() : reject(new Error(cmd + " exited " + code))));
  });
}

async function binary() {
  const { goos, arch, ext, bin } = platform();
  const dir = path.join(os.homedir(), ".cache", "podstack-mcp", VERSION);
  const dest = path.join(dir, bin);
  if (fs.existsSync(dest)) return dest;
  fs.mkdirSync(dir, { recursive: true });
  const name = "podstack_" + goos + "_" + arch + "." + ext;
  const url = "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/" + TAG + "/" + name;
  const archive = path.join(dir, name);
  process.stderr.write("podstack-mcp: downloading " + url + "\n");
  await download(url, archive);
  await extract(archive, dir, ext);
  if (!fs.existsSync(dest)) {
    throw new Error("archive did not contain " + bin);
  }
  fs.chmodSync(dest, 0o755);
  return dest;
}

binary()
  .then((bin) => {
    const child = spawn(bin, ["mcp", "serve", ...process.argv.slice(2)], { stdio: "inherit" });
    child.on("exit", (code, signal) => {
      if (signal) process.kill(process.pid, signal);
      process.exit(code == null ? 1 : code);
    });
  })
  .catch((err) => {
    process.stderr.write("podstack-mcp: " + err.message + "\n");
    process.exit(1);
  });
