/* assist-2026f-6-timer.js
   Interactive 10:00 Pitch Timer + timer-free Open Q&A toggle for Team Showcase slides.
   Shortcuts (active only on a Team Showcase slide):
     T = Start / Pause pitch timer
     R = Reset pitch timer to 10:00
     Q = Switch between Pitch Timer and Open Q&A (no timer)
   Never intercepts RevealJS arrow keys, Space, S, O, or F. */
(function () {
  "use strict";

  var DEFAULT_SECONDS = 600;
  var controllers = new WeakMap();

  function formatTime(totalSec) {
    var s = Math.max(0, Math.floor(totalSec));
    var mins = Math.floor(s / 60);
    var secs = s % 60;
    return (mins < 10 ? "0" : "") + mins + ":" + (secs < 10 ? "0" : "") + secs;
  }

  function initStage(stage) {
    if (controllers.has(stage)) return controllers.get(stage);

    var duration = parseInt(stage.getAttribute("data-duration") || DEFAULT_SECONDS, 10);
    if (!duration || duration < 1) duration = DEFAULT_SECONDS;

    var panel = stage.querySelector(".a6-pitch-panel");
    var clockEl = stage.querySelector("[data-a6-clock]");
    var barEl = stage.querySelector("[data-a6-bar]");
    var statusEl = stage.querySelector("[data-a6-status]");
    var startBtn = stage.querySelector("[data-a6-action='toggle']");
    var resetBtn = stage.querySelector("[data-a6-action='reset']");
    var qaBtns = stage.querySelectorAll("[data-a6-action='qa']");

    var remaining = duration;
    var running = false;
    var qaMode = false;
    var intervalId = null;
    var endTimeMs = null;

    function syncRemaining() {
      if (!running || endTimeMs === null) return;
      var left = Math.ceil((endTimeMs - Date.now()) / 1000);
      if (left <= 0) {
        remaining = 0;
        pause();
      } else if (left !== remaining) {
        remaining = left;
        render();
      }
    }

    function render() {
      if (clockEl) clockEl.textContent = formatTime(remaining);
      if (barEl) {
        var pct = Math.max(0, Math.min(100, (remaining / duration) * 100));
        barEl.style.width = pct.toFixed(2) + "%";
      }
      if (panel) {
        panel.classList.remove("is-warn", "is-danger", "is-over");
        if (remaining <= 0) {
          panel.classList.add("is-over");
        } else if (remaining <= 60) {
          panel.classList.add("is-danger");
        } else if (remaining <= 120) {
          panel.classList.add("is-warn");
        }
      }
      if (statusEl) {
        if (remaining <= 0) {
          statusEl.textContent = "Time is up · Switch to Open Q&A";
        } else if (remaining <= 60) {
          statusEl.textContent = "Final minute · Wrap up";
        } else if (remaining <= 120) {
          statusEl.textContent = "2 minutes left · Wrap up demo";
        } else if (running) {
          statusEl.textContent = "Pitch in progress · Demo included";
        } else if (remaining < duration) {
          statusEl.textContent = "Paused · 10 min Pitch";
        } else {
          statusEl.textContent = "10 min Pitch · Demo included";
        }
      }
      if (startBtn) {
        startBtn.textContent = running
          ? "Pause (T)"
          : remaining < duration && remaining > 0
            ? "Resume (T)"
            : "Start Pitch (T)";
      }
      stage.classList.toggle("is-qa-mode", qaMode);
    }

    function pause() {
      if (running && endTimeMs !== null) {
        remaining = Math.max(0, Math.ceil((endTimeMs - Date.now()) / 1000));
      }
      if (intervalId !== null) {
        window.clearInterval(intervalId);
        intervalId = null;
      }
      endTimeMs = null;
      running = false;
      render();
    }

    function start() {
      if (qaMode) qaMode = false;
      if (remaining <= 0) remaining = duration;
      if (running) return;
      running = true;
      endTimeMs = Date.now() + remaining * 1000;
      render();
      intervalId = window.setInterval(syncRemaining, 250);
    }

    function toggleRun() {
      if (running) {
        pause();
      } else {
        start();
      }
    }

    function reset() {
      pause();
      remaining = duration;
      render();
    }

    function toggleQA() {
      if (!qaMode) {
        pause();
        qaMode = true;
      } else {
        qaMode = false;
      }
      render();
    }

    if (startBtn) {
      startBtn.addEventListener("click", function (e) {
        e.stopPropagation();
        startBtn.blur();
        toggleRun();
      });
    }
    if (resetBtn) {
      resetBtn.addEventListener("click", function (e) {
        e.stopPropagation();
        resetBtn.blur();
        reset();
      });
    }
    qaBtns.forEach(function (btn) {
      btn.addEventListener("click", function (e) {
        e.stopPropagation();
        btn.blur();
        toggleQA();
      });
    });

    var ctrl = { pause: pause, sync: syncRemaining, toggleRun: toggleRun, reset: reset, toggleQA: toggleQA };
    controllers.set(stage, ctrl);
    render();
    return ctrl;
  }

  function getActiveStage() {
    if (window.Reveal && typeof window.Reveal.getCurrentSlide === "function") {
      var cur = window.Reveal.getCurrentSlide();
      if (cur) return cur.querySelector("[data-a6-team]");
    }
    return document.querySelector(".reveal .slides section.present [data-a6-team]");
  }

  function boot() {
    var stages = document.querySelectorAll("[data-a6-team]");
    stages.forEach(initStage);

    document.addEventListener("visibilitychange", function () {
      if (!document.hidden) {
        stages.forEach(function (st) {
          if (controllers.has(st)) controllers.get(st).sync();
        });
      }
    });

    if (window.Reveal && typeof window.Reveal.on === "function") {
      window.Reveal.on("slidechanged", function (ev) {
        if (ev && ev.previousSlide) {
          var prev = ev.previousSlide.querySelector("[data-a6-team]");
          if (prev && controllers.has(prev)) controllers.get(prev).pause();
        }
      });
    }

    document.addEventListener("keydown", function (e) {
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      var tag = (e.target && e.target.tagName) ? e.target.tagName.toLowerCase() : "";
      if (tag === "input" || tag === "textarea" || tag === "select") return;
      if (window.Reveal) {
        if (typeof window.Reveal.isOverview === "function" && window.Reveal.isOverview()) return;
        if (typeof window.Reveal.isPaused === "function" && window.Reveal.isPaused()) return;
      }

      var stage = getActiveStage();
      if (!stage) return;
      var ctrl = initStage(stage);
      var key = (e.key || "").toLowerCase();

      if (key === "t") {
        e.preventDefault();
        ctrl.toggleRun();
      } else if (key === "r") {
        e.preventDefault();
        ctrl.reset();
      } else if (key === "q") {
        e.preventDefault();
        ctrl.toggleQA();
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
