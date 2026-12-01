// NeonPi - petit script : horloge, onglets d'installation, version mise en avant selon l'appareil.
(function () {
  "use strict";

  // Horloge de l'en-tete, comme dans l'appli
  var clock = document.getElementById("clock");
  function tick() {
    var d = new Date();
    clock.textContent = ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2);
  }
  tick();
  setInterval(tick, 10000);

  // Onglets d'installation : etapes + apercus de la plateforme choisie
  // (fleches gauche/droite comme dans le menu)
  var tabs = Array.prototype.slice.call(document.querySelectorAll('[role="tab"]'));
  function selectTab(id) {
    tabs.forEach(function (t) {
      var on = t.id === "tab-" + id;
      t.setAttribute("aria-selected", on ? "true" : "false");
      t.tabIndex = on ? 0 : -1;
      document.getElementById(t.getAttribute("aria-controls")).hidden = !on;
    });
  }
  tabs.forEach(function (t, i) {
    t.addEventListener("click", function () { selectTab(t.id.slice(4)); });
    t.addEventListener("keydown", function (e) {
      var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
      if (!d) return;
      var n = tabs[(i + d + tabs.length) % tabs.length];
      selectTab(n.id.slice(4));
      n.focus();
      e.preventDefault();
    });
  });

  // Detection de la plateforme du visiteur
  var ua = navigator.userAgent || "";
  var os = /Android/i.test(ua) ? "android"
    : /Windows/i.test(ua) ? "windows"
    : /Linux|X11|CrOS/i.test(ua) ? "linux" : null;
  var names = { windows: "Windows", linux: "Raspberry Pi", android: "Android" };
  if (os) {
    var card = document.querySelector('.dl[data-os="' + os + '"]');
    var link = card && card.querySelector(".btn-dl");
    if (card && link) {
      card.classList.add("recommended");
      var main = document.getElementById("cta-main");
      main.href = link.getAttribute("href");
      main.setAttribute("download", "");
      document.getElementById("cta-label").textContent = "TÉLÉCHARGER POUR " + names[os].toUpperCase();
      document.getElementById("cta-sub").textContent = "Version 1.0.0 · " + link.querySelector(".size").textContent;
      document.getElementById("detected").textContent = "Ta version est mise en avant.";
    }
    selectTab(os);
  }
})();
