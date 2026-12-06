(function () {
  var select = document.getElementById("jump-select");
  if (!select) return;

  select.addEventListener("change", function () {
    var target = select.value;
    if (!target) return;
    var id = target.slice(1);
    var el = document.getElementById(id);
    if (el) {
      el.scrollIntoView({ behavior: "smooth", block: "start" });
      if (history.replaceState) {
        history.replaceState(null, "", target);
      } else {
        location.hash = target;
      }
    }
    select.selectedIndex = 0;
  });
})();
