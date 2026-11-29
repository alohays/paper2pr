/* Slide 30: Interactive MolmoBot Dual-Stream & 7-Concept Hook Explorer */
(function () {
  "use strict";

  var CONCEPTS = {
    ee: {
      label: "1. EE Position",
      stream: "VLM L20 (also AE L12)",
      vlmLayers: [20],
      aeLayers: [12],
      vlmTokens: ["hdr_txt"],
      vlmLit: true,
      aeLit: true,
      hook: "transformer.blocks.20 (hdr_txt mean)",
      geom: "Near-Euclidean 3-D Subspace (rank 3)",
      metric: "VLM R^2 = 0.92 (MAE 2.7/4.0/2.7 cm) | AE R^2 = 0.998"
    },
    target: {
      label: "2. Target Position",
      stream: "VLM L21 -> AE L18+ (Cross-Attn)",
      vlmLayers: [12, 16, 20, 21],
      aeLayers: [18, 22],
      vlmTokens: ["txt_instr", "last_tok"],
      vlmLit: true,
      aeLit: true,
      hook: "transformer.blocks.21 (txt_instr mean)",
      geom: "Near-Euclidean 3-D Subspace (target only)",
      metric: "VLM R^2 = 0.75 (within-house 0.57) | Emerges L12-21"
    },
    distance: {
      label: "3. Distance",
      stream: "VLM L21 & AE L35",
      vlmLayers: [21],
      aeLayers: [35],
      vlmTokens: ["last_tok"],
      vlmLit: true,
      aeLit: true,
      hook: "transformer.blocks.21 (last_tok) & action_expert.blocks.35",
      geom: "Two Orthogonal Rulers (L-curve at 15 cm)",
      metric: "m-ruler R^2 = 0.81 | cm-ruler R^2 = 0.70 | cos = 0.04"
    },
    contact: {
      label: "4. Contact",
      stream: "VLM L24 (starts Wrist L0)",
      vlmLayers: [0, 16, 24],
      aeLayers: [],
      vlmTokens: ["img_wrist", "txt_all", "last_tok"],
      vlmLit: true,
      aeLit: false,
      hook: "transformer.blocks.24 (txt_all mean)",
      geom: "1-D Linear Discriminant (genuine contact code)",
      metric: "Natural Acc 91.3% (AUC 0.954) | Early-touch 86% | Slip 92%"
    },
    phase: {
      label: "5. Task Phase",
      stream: "Action Expert L24 & VLM L31",
      vlmLayers: [29, 31],
      aeLayers: [24],
      vlmTokens: ["img_exo", "img_wrist", "txt_all"],
      vlmLit: true,
      aeLit: true,
      hook: "action_expert.blocks.24 (16 action token mean, flow step 10)",
      geom: "4 Ordered Clusters (inferred from inter-frame motion)",
      metric: "AE Bal.Acc 0.92 | Freeze reach -> +43pp gripper close"
    },
    wrist: {
      label: "6. Wrist Orientation",
      stream: "Action Expert L9 (Belief)",
      vlmLayers: [],
      aeLayers: [9],
      vlmTokens: [],
      vlmLit: false,
      aeLit: true,
      hook: "action_expert.blocks.9 (Circular AE chart edit)",
      geom: "Open Curved Arc (+/-172.8 deg limit, H1 = 0)",
      metric: "PC1 79.5% + PC2 17.9% | Belief edit -> -0.33x compensation"
    },
    gripper: {
      label: "7. Gripper",
      stream: "Action Expert L32 (Action)",
      vlmLayers: [20, 28],
      aeLayers: [32],
      vlmTokens: ["last_tok"],
      vlmLit: false,
      aeLit: true,
      hook: "action_expert.blocks.32 (pullback delta on all 16 tokens)",
      geom: "1-D Dominant Action Axis (70% var, stable rank 1.43)",
      metric: "Top-1 R^2 = 0.860 | VLM L28+ reads 0.85 but flips 0%"
    }
  };

  var VLM_CHECKPOINTS = [0, 4, 8, 12, 16, 20, 21, 24, 28, 29, 31, 35];
  var AE_CHECKPOINTS  = [0, 4, 8, 9, 12, 16, 18, 22, 24, 28, 32, 35];

  function initExplorer() {
    var root = document.getElementById("vg-explorer");
    if (!root) return;

    var vlmRail = document.getElementById("vge-vlm-rail");
    var aeRail  = document.getElementById("vge-ae-rail");
    var vlmBox  = document.getElementById("vge-vlm-box");
    var aeBox   = document.getElementById("vge-ae-box");
    var detail  = document.getElementById("vge-detail");
    var btns    = root.querySelectorAll(".vge-btn");

    if (vlmRail) {
      vlmRail.innerHTML = VLM_CHECKPOINTS.map(function (L) {
        return '<div class="vge-layer" data-vlm-l="' + L + '">L' + L + "</div>";
      }).join("");
    }
    if (aeRail) {
      aeRail.innerHTML = AE_CHECKPOINTS.map(function (L) {
        return '<div class="vge-layer" data-ae-l="' + L + '">L' + L + "</div>";
      }).join("");
    }

    function select(key) {
      var c = CONCEPTS[key];
      if (!c) return;
      btns.forEach(function (b) {
        b.classList.toggle("active", b.dataset.concept === key);
      });
      root.querySelectorAll("[data-vge-tok]").forEach(function (el) {
        el.classList.toggle("lit", c.vlmTokens.indexOf(el.dataset.vgeTok) >= 0);
      });
      root.querySelectorAll("[data-vlm-l]").forEach(function (el) {
        var L = Number(el.dataset.vlmL);
        el.classList.remove("lit-vlm", "lit-warn");
        if (c.vlmLayers.indexOf(L) >= 0) {
          el.classList.add(key === "gripper" && L >= 28 ? "lit-warn" : "lit-vlm");
        }
      });
      root.querySelectorAll("[data-ae-l]").forEach(function (el) {
        var L = Number(el.dataset.aeL);
        el.classList.toggle("lit-ae", c.aeLayers.indexOf(L) >= 0);
      });
      if (vlmBox) vlmBox.classList.toggle("lit-vlm", c.vlmLit);
      if (aeBox)  aeBox.classList.toggle("lit-ae", c.aeLit);
      if (detail) {
        detail.innerHTML =
          "<strong>" + c.label + "</strong> &nbsp;&middot;&nbsp; " + c.geom + "<br>" +
          "<strong>Hook:</strong> <code>" + c.hook + "</code> &nbsp;|&nbsp; " +
          "<strong>Score:</strong> " + c.metric;
      }
    }

    btns.forEach(function (b) {
      b.addEventListener("click", function (e) {
        e.stopPropagation();
        select(b.dataset.concept);
        b.blur();
      });
    });
    select("target");
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initExplorer);
  } else {
    initExplorer();
  }
})();
