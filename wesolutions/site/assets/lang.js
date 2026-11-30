// Language for the wesolutions site: ?lang=ar|en, then the visitor's last choice, then the browser's language.
// Sets <html class="en|ar" lang dir>, wires the #lang button if there is one, and fires a "ws-lang" event on change.
(function () {
  var root = document.documentElement;
  function set(l) {
    root.className = l; root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr';
    try { localStorage.setItem('ws-lang', l); } catch (e) { /* private mode: not kept */ }
    document.dispatchEvent(new Event('ws-lang'));
  }
  var l = new URLSearchParams(location.search).get('lang');
  if (l !== 'ar' && l !== 'en') { try { l = localStorage.getItem('ws-lang'); } catch (e) { l = null; } }
  if (l !== 'ar' && l !== 'en') l = /^ar/i.test(navigator.language || '') ? 'ar' : 'en';
  set(l);
  var b = document.getElementById('lang');
  if (b) b.addEventListener('click', function () { set(root.classList.contains('ar') ? 'en' : 'ar'); });
  window.wsLang = function () { return root.classList.contains('ar') ? 'ar' : 'en'; };
})();
