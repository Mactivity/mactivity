// mactivity.app: the menu button in the nav at phone widths. Loaded by every page; no libraries,
// no storage, no network. Without JavaScript the button stays hidden and the footer has the links.
(() => {
  "use strict";
  const nav = document.querySelector("nav");
  const button = nav && nav.querySelector(".menu-button");
  const menu = document.getElementById("nav-menu");
  if (!button || !menu) return;
  button.hidden = false;
  const isOpen = () => button.getAttribute("aria-expanded") === "true";
  function set(open, refocus) {
    nav.classList.toggle("open", open);
    button.setAttribute("aria-expanded", String(open));
    if (!open && refocus) button.focus();
  }
  button.addEventListener("click", () => set(!isOpen()));
  // Choosing a link closes it (Tour and Features stay on the same page).
  menu.addEventListener("click", (event) => { if (event.target.closest("a")) set(false); });
  document.addEventListener("click", (event) => { if (isOpen() && !nav.contains(event.target)) set(false); });
  document.addEventListener("keydown", (event) => { if (event.key === "Escape" && isOpen()) set(false, nav.contains(document.activeElement)); });
  // Tabbing on past the last link closes it too, so it never sits open behind the focus.
  nav.addEventListener("focusout", (event) => { if (isOpen() && event.relatedTarget && !nav.contains(event.relatedTarget)) set(false); });
  // Back at a width that shows the links in the bar, nothing is left open.
  matchMedia("(min-width: 721px)").addEventListener("change", () => set(false));
})();
