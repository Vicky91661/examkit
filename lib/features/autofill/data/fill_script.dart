import 'dart:convert';

/// JavaScript run inside portal pages. It reads form controls and sets the
/// values Dart decided on. To choose in a custom dropdown it opens it and
/// clicks the option, like a person would; it never presses buttons, ticks
/// checkboxes or submits. Same-origin iframes are included.
///
/// [collectScript] and [applyScript] wait for dropdowns to open, so they
/// run asynchronously: start one with `runJavaScript`, then poll
/// [resultScript] with the same id until it returns something.
const _frames = r'''
function ekDocs() {
  var out = [document];
  for (var i = 0; i < out.length; i++) {
    var fr = out[i].querySelectorAll('iframe, frame');
    for (var j = 0; j < fr.length; j++) {
      try { if (fr[j].contentDocument) out.push(fr[j].contentDocument); } catch (e) {}
    }
  }
  return out;
}
function ekFind(ref) {
  var d = ekDocs();
  for (var i = 0; i < d.length; i++) {
    var all = d[i].querySelectorAll('[data-examkit-id="' + ref + '"]');
    if (all.length) return Array.prototype.slice.call(all);
  }
  return [];
}
''';

/// Label, section, reference and custom-dropdown helpers shared by the
/// scripts below.
const _helpers = r'''
  window.__ekN = window.__ekN || 0;
  var CONTROLS = 'input:not([type=hidden]), select, textarea, app-dropdown, mat-select, ng-select, [role=combobox]';
  function clean(t) { return (t || '').replace(/\s+/g, ' ').trim().slice(0, 140); }
  function sleep(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  function visible(el) {
    var r = el.getClientRects();
    if (!r.length) return false;
    var s = el.ownerDocument.defaultView.getComputedStyle(el);
    return s.visibility !== 'hidden' && s.display !== 'none';
  }
  function ref(el) {
    if (!el.getAttribute('data-examkit-id')) el.setAttribute('data-examkit-id', 'e' + (++window.__ekN));
    return el.getAttribute('data-examkit-id');
  }
  function ownText(el) {
    var c = el.cloneNode(true);
    var inner = c.querySelectorAll('input, select, textarea, option, script, style, small, .form-text');
    for (var i = 0; i < inner.length; i++) inner[i].remove();
    return clean(c.textContent);
  }
  function hasControl(el) { return el.matches && (el.matches(CONTROLS) || !!el.querySelector(CONTROLS)); }
  // Text just before an element, looking up to 6 levels out (wrapped
  // inputs such as Angular Material), and stopping at the previous field.
  function textBefore(el) {
    var node = el;
    for (var up = 0; up < 6 && node; up++, node = node.parentElement) {
      var p = node.previousElementSibling;
      for (var k = 0; k < 3 && p; k++, p = p.previousElementSibling) {
        if (hasControl(p)) return '';
        var t = ownText(p);
        if (t && t.length < 120) return t;
      }
      if (node.parentElement && node.parentElement.tagName === 'FORM') break;
    }
    return '';
  }
  function labelOf(el) {
    var doc = el.ownerDocument;
    if (el.labels && el.labels.length) return ownText(el.labels[0]);
    var wrap = el.closest('label');
    if (wrap) return ownText(wrap);
    if (el.getAttribute('aria-label')) return clean(el.getAttribute('aria-label'));
    var by = el.getAttribute('aria-labelledby');
    if (by && doc.getElementById(by.split(' ')[0])) return clean(doc.getElementById(by.split(' ')[0]).textContent);
    var field = el.closest('mat-form-field');
    if (field) {
      var ml = field.querySelector('mat-label');
      if (ml) return clean(ml.textContent);
    }
    var cell = el.closest('td, th');
    if (cell) {
      var prev = cell.previousElementSibling;
      while (prev && !ownText(prev)) prev = prev.previousElementSibling;
      if (prev) return ownText(prev);
    }
    return textBefore(el) || clean(el.getAttribute('title'));
  }
  // A radio button's own text: its label, or the label/text right after it.
  function optionLabel(el) {
    if (el.labels && el.labels.length) return ownText(el.labels[0]);
    var wrap = el.closest('label');
    if (wrap) return ownText(wrap);
    var n = el.nextElementSibling;
    if (n && /^(LABEL|SPAN)$/.test(n.tagName) && ownText(n)) return ownText(n);
    var s = el.nextSibling;
    if (s && s.nodeType === 3 && clean(s.textContent)) return clean(s.textContent);
    return el.value || '';
  }
  // The question a radio group answers: legend, table cell, or the text
  // before the smallest box holding the whole group.
  function radioLabel(el) {
    var fs = el.closest('fieldset');
    if (fs) { var lg = fs.querySelector('legend'); if (lg) return clean(lg.textContent); }
    var rg = el.closest('[role=radiogroup]');
    if (rg && rg.getAttribute('aria-label')) return clean(rg.getAttribute('aria-label'));
    var c = el.closest('td');
    if (c && c.previousElementSibling && ownText(c.previousElementSibling)) return ownText(c.previousElementSibling);
    var box = el.parentElement;
    for (var i = 0; i < 5 && box; i++, box = box.parentElement) {
      var same = 0, rs = box.querySelectorAll('input[type=radio]');
      for (var j = 0; j < rs.length; j++) if (rs[j].name === el.name) same++;
      if (same >= 2) break;
    }
    if (!box) return '';
    // The question inside the same box, before the first choice.
    for (var c = box.firstElementChild; c; c = c.nextElementSibling) {
      if (hasControl(c)) break;
      var q = ownText(c);
      if (q && q.length < 200) return q;
    }
    return textBefore(box);
  }
  // The headings a field sits under, nearest first, joined by " | " (at
  // most two): "Grading System | Matriculation / Secondary (10th)". A
  // heading may be nested in a header block before the field's box
  // (number badge, title, subtitle), or be a sibling earlier in a flat form.
  var HEADS = 'legend, h1, h2, h3, h4, h5, h6, caption, [role=heading], .card-header, .card-title, .panel-heading, .panel-title, .section-title, .heading';
  function headingIn(n) {
    if (!n || n.nodeType !== 1 || hasControl(n)) return '';
    if (n.matches(HEADS) || /(^|[\s_-])(title|heading|header|caption)([\s_-]|$)/i.test(typeof n.className === 'string' ? n.className : '')) {
      return clean(n.textContent);
    }
    var h = n.querySelector(HEADS);
    return h ? clean(h.textContent) : '';
  }
  function contextOf(el) {
    var found = [];
    var node = el;
    for (var i = 0; i < 12 && node && found.length < 2; i++, node = node.parentElement) {
      if (node.tagName === 'BODY') break;
      var t = '';
      var p = node.previousElementSibling;
      for (var k = 0; k < 15 && p && !t; k++, p = p.previousElementSibling) t = headingIn(p);
      // Styled text standing in for a heading, right before the box.
      var q = node.previousElementSibling;
      if (!t && node !== el && q && !hasControl(q)) {
        var b = q.querySelector('strong, b, [class*="font-bold"], [class*="font-semibold"], [class*="fw-bold"]');
        if (b && clean(q.textContent).length < 140) t = clean(b.textContent);
      }
      if (!t && node !== el) {
        var own = node.querySelector(':scope > legend, :scope > caption');
        if (own && !own.contains(el)) t = clean(own.textContent);
      }
      if (t && found.indexOf(t) < 0) found.push(t);
    }
    return found.join(' | ').slice(0, 200);
  }

  // Custom dropdowns: SSC's app-dropdown, Angular Material mat-select,
  // ng-select and ARIA comboboxes. Options often exist only while open.
  function overlayOptions(doc) {
    return Array.prototype.slice.call(doc.querySelectorAll('.cdk-overlay-container mat-option, .cdk-overlay-container [role=option], body > .ng-dropdown-panel .ng-option'));
  }
  function widgetOf(el) {
    var doc = el.ownerDocument;
    var tag = el.tagName;
    if (tag === 'APP-DROPDOWN') {
      return {
        label: function () { return clean(el.getAttribute('label')) || ownText(el.querySelector('.label') || el); },
        current: function () { var v = el.querySelector('.select-type, .value-area'); return v ? ownText(v) : ''; },
        open: function () { var t = el.querySelector('.value-area'); if (t) t.click(); },
        close: function () { if (el.querySelector('.drop-list')) { var t = el.querySelector('.value-area'); if (t) t.click(); } },
        options: function () { return Array.prototype.slice.call(el.querySelectorAll('.drop-list li')); },
      };
    }
    if (tag === 'MAT-SELECT') {
      return {
        label: function () { return labelOf(el); },
        current: function () { var v = el.querySelector('.mat-mdc-select-value-text, .mat-select-value-text'); return v ? clean(v.textContent) : ''; },
        open: function () { (el.querySelector('.mat-mdc-select-trigger, .mat-select-trigger') || el).click(); },
        close: function () {
          var b = doc.querySelector('.cdk-overlay-backdrop');
          if (b) b.click(); else el.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
        },
        options: function () { return overlayOptions(doc); },
      };
    }
    if (tag === 'NG-SELECT') {
      return {
        label: function () { return labelOf(el); },
        current: function () { var v = el.querySelector('.ng-value-label'); return v ? clean(v.textContent) : ''; },
        open: function () {
          var t = el.querySelector('.ng-select-container') || el;
          t.dispatchEvent(new MouseEvent('mousedown', { bubbles: true }));
        },
        close: function () { el.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true })); },
        options: function () {
          var own = el.querySelectorAll('.ng-option');
          return own.length ? Array.prototype.slice.call(own) : overlayOptions(doc);
        },
      };
    }
    // ARIA combobox that is not a text box.
    return {
      label: function () { return labelOf(el); },
      current: function () { return ownText(el); },
      open: function () { el.click(); },
      close: function () { if (el.getAttribute('aria-expanded') === 'true') el.click(); },
      options: function () {
        var id = el.getAttribute('aria-controls') || el.getAttribute('aria-owns');
        var list = id && doc.getElementById(id);
        return list ? Array.prototype.slice.call(list.querySelectorAll('[role=option]')) : [];
      },
    };
  }
  function customWidgets(doc) {
    var out = [];
    var els = doc.querySelectorAll('app-dropdown, mat-select, ng-select, [role=combobox]:not(input):not(select)');
    for (var i = 0; i < els.length; i++) {
      var el = els[i];
      if (out.some(function (o) { return o.contains(el) || el.contains(o); })) continue;
      if (!visible(el) || el.getAttribute('aria-disabled') === 'true' || el.classList.contains('ng-select-disabled')) continue;
      out.push(el);
    }
    return out;
  }
  async function openFor(w) {
    var opts = w.options();
    if (opts.length) return { opts: opts, opened: false };
    w.open();
    for (var t = 0; t < 15 && !(opts = w.options()).length; t++) await sleep(60);
    return { opts: opts, opened: true };
  }
  // Native selects hidden behind select2, chosen or bootstrap-select.
  function enhancedSelect(el) {
    if (el.tagName !== 'SELECT') return false;
    var n = el.nextElementSibling;
    return el.classList.contains('select2-hidden-accessible') ||
      !!(n && n.matches('.select2, .select2-container, .chosen-container')) ||
      !!(el.parentElement && el.parentElement.classList.contains('bootstrap-select'));
  }
  // Read-only date boxes filled by a date picker.
  function datePickerBox(el) {
    return el.tagName === 'INPUT' && /datepicker|hasDatepicker|date/i.test((el.className || '') + ' ' + (el.id || '')) ||
      /dd|yyyy/i.test(el.placeholder || '');
  }
  // Angular Material date boxes often refuse typing: pick the date in the
  // calendar (years, then month, then day). [iso] is yyyy-MM-dd.
  async function pickMatDate(el, iso) {
    var d = iso.split('-').map(Number);
    var field = el.closest('mat-form-field') || el.parentElement;
    var toggle = field && field.querySelector('mat-datepicker-toggle button, .mat-datepicker-toggle button');
    if (!toggle) return false;
    toggle.click();
    var doc = el.ownerDocument, cal = null;
    for (var t = 0; t < 30 && !(cal = doc.querySelector('mat-calendar')); t++) await sleep(50);
    if (!cal) return false;
    function cells() { return Array.prototype.slice.call(cal.querySelectorAll('.mat-calendar-body-cell')); }
    function find(text) { return cells().filter(function (c) { return clean(c.textContent) === text; })[0]; }
    function closeCal() { var b = doc.querySelector('.cdk-overlay-backdrop'); if (b) b.click(); }
    if (!cal.querySelector('mat-multi-year-view')) {
      cal.querySelector('.mat-calendar-period-button').click();
      await sleep(150);
    }
    for (var k = 0; k < 12; k++) {
      var yc = find(String(d[0]));
      if (yc) break;
      var first = Number(clean((cells()[0] || {}).textContent));
      var nav = cal.querySelector(d[0] < first ? '.mat-calendar-previous-button' : '.mat-calendar-next-button');
      if (!nav || nav.disabled) break;
      nav.click();
      await sleep(120);
    }
    var y = find(String(d[0]));
    if (!y || y.getAttribute('aria-disabled') === 'true') { closeCal(); return false; }
    y.click();
    await sleep(150);
    var months = cells();
    if (months.length < 12) { closeCal(); return false; }
    months[d[1] - 1].click();
    await sleep(150);
    var day = find(String(d[2]));
    if (!day || day.getAttribute('aria-disabled') === 'true') { closeCal(); return false; }
    day.click();
    await sleep(200);
    return !!el.value;
  }
  // Mutations ExamKit causes itself are not "new content".
  function busy(on) { window.__ekBusyAt = Date.now(); window.__ekBusy = on; }
  // Requests the page has in flight (XHR, jQuery and fetch). Some portals
  // validate each field on the server and hand back a fresh security token
  // with every answer (IBPS: the hidden "ps" field); if fields are filled
  // all at once, the answers race and an old token wins, and the final
  // submit is refused ("Unauthorized Access"). So fills wait for quiet.
  (function hookNet() {
    var w = window;
    if (w.__ekNetHooked) return;
    w.__ekNetHooked = true;
    w.__ekNet = 0;
    function done() { w.__ekNet = Math.max(0, w.__ekNet - 1); }
    try {
      var send = XMLHttpRequest.prototype.send;
      XMLHttpRequest.prototype.send = function () {
        w.__ekNet++;
        var counted = true;
        this.addEventListener('loadend', function () { if (counted) { counted = false; done(); } });
        try { return send.apply(this, arguments); } catch (e) { if (counted) { counted = false; done(); } throw e; }
      };
    } catch (e) {}
    try {
      if (w.fetch) {
        var f = w.fetch;
        w.fetch = function () {
          w.__ekNet++;
          var p;
          try { p = f.apply(this, arguments); } catch (e) { done(); throw e; }
          return p.then(function (r) { done(); return r; }, function (e) { done(); throw e; });
        };
      }
    } catch (e) {}
  })();
  function netIdle() {
    return (window.__ekNet || 0) === 0 && !(window.jQuery && window.jQuery.active > 0);
  }
  /// Waits until the page has had no request in flight for a moment
  /// (at most [maxMs]).
  async function settle(maxMs) {
    var start = Date.now(), quiet = 0;
    await sleep(40);
    while (Date.now() - start < (maxMs || 5000)) {
      if (netIdle()) { quiet += 40; if (quiet >= 120) return; } else quiet = 0;
      await sleep(40);
    }
  }
''';

/// Wraps an async JavaScript body so its result can be read with
/// [resultScript] (WebViews can't wait for a promise themselves).
String _async(String id, String body) => '''(function () {
  window.__ekRes = window.__ekRes || {};
  delete window.__ekRes[${jsonEncode(id)}];
  (async function () {
$body
  })().then(function (v) { window.__ekRes[${jsonEncode(id)}] = JSON.stringify({ ok: v }); },
            function (e) { window.__ekRes[${jsonEncode(id)}] = JSON.stringify({ err: String((e && e.message) || e) }); });
  return 'started';
})()''';

/// The result of an async script: `{"ok": …}` or `{"err": "…"}`, or null
/// while it is still running.
String resultScript(String id) => '''(function () {
  var r = window.__ekRes && window.__ekRes[${jsonEncode(id)}];
  if (r) delete window.__ekRes[${jsonEncode(id)}];
  return r || null;
})()''';

/// Collects the page's fields (see FormFieldInfo.fromJson) as a JSON
/// string. File inputs are included (type file) so kit files can be
/// attached; custom dropdowns come as tag select, type custom.
String collectScript(String id) => _async(id, '''
$_frames
$_helpers
  busy(true);
  try {
  var skip = /^(hidden|submit|button|reset|image|checkbox|password|search|color|range)\$/;
  var out = [], groups = {};
  var docs = ekDocs();
  for (var d = 0; d < docs.length; d++) {
    var doc = docs[d];
    var els = doc.querySelectorAll('input, select, textarea, app-dropdown, mat-select, ng-select, [role=combobox]:not(input):not(select)');
    var customs = customWidgets(doc);
    for (var i = 0; i < els.length; i++) {
      var el = els[i], type = (el.type || '').toLowerCase();
      if (/^(APP-DROPDOWN|MAT-SELECT|NG-SELECT)\$/.test(el.tagName) || el.getAttribute('role') === 'combobox' && !/^(INPUT|SELECT)\$/.test(el.tagName)) {
        if (customs.indexOf(el) < 0) continue;
        var w = widgetOf(el);
        var cur = w.current();
        var texts;
        if (cur && !/^(select|choose|--|please)/i.test(cur)) {
          texts = [cur]; // already chosen: no need to open it
        } else {
          var r = await openFor(w);
          texts = r.opts.map(function (o) { return clean(o.textContent); });
          if (r.opened) { w.close(); await sleep(40); }
        }
        out.push({ ref: ref(el), tag: 'select', type: 'custom', label: w.label(), context: contextOf(el), name: '',
                   placeholder: '', value: '', options: texts.map(function (t, k) { return [String(k), t]; }),
                   selectedIndex: texts.indexOf(cur) });
        continue;
      }
      // Styled upload buttons hide the real file input; select2 & co. hide
      // the real select; date pickers make their box read-only.
      var hiddenOk = type === 'file' || enhancedSelect(el);
      var ro = el.readOnly && datePickerBox(el);
      if (el.disabled || (el.readOnly && !ro) || skip.test(type) || (!hiddenOk && !visible(el))) continue;
      if (el.closest('app-dropdown, mat-select, ng-select')) continue;
      var meta = clean((el.name || '') + ' ' + (el.id || ''));
      if (type === 'radio') {
        var key = (el.form ? 'f' : 'd') + ':' + el.name;
        var g = groups[key];
        if (!g) {
          var gid = el.getAttribute('data-examkit-id') || ('g' + (++window.__ekN));
          g = groups[key] = { ref: gid, tag: 'radio', type: 'radio', label: radioLabel(el), context: contextOf(el), name: meta,
                              placeholder: '', value: '', options: [], selectedIndex: -1 };
          out.push(g);
        }
        el.setAttribute('data-examkit-id', g.ref);
        if (el.checked) g.selectedIndex = g.options.length;
        g.options.push([el.value || '', optionLabel(el)]);
        continue;
      }
      var f = { ref: ref(el), tag: el.tagName.toLowerCase(), type: type, label: labelOf(el), context: contextOf(el),
                name: meta, placeholder: clean(el.placeholder), value: el.tagName === 'SELECT' ? '' : (el.value || ''),
                maxLength: el.maxLength > 0 ? el.maxLength : null, readOnly: ro };
      if (el.tagName === 'SELECT') {
        f.options = Array.prototype.map.call(el.options, function (o) { return [o.value, clean(o.text)]; });
        f.selectedIndex = el.selectedIndex;
      }
      if (type === 'file') { f.value = el.files && el.files.length ? el.files[0].name : ''; f.accept = el.accept || ''; }
      out.push(f);
    }
  }
  return JSON.stringify(out);
  } finally { busy(false); }
''');

/// Applies a plan (FillAction.toJson list); the result is how many fields
/// were set.
String applyScript(String id, List<Map<String, dynamic>> actions) => _async(id, '''
$_frames
$_helpers
  var actions = ${jsonEncode(actions)};
  function fire(el, names) {
    names.forEach(function (n) { el.dispatchEvent(new Event(n, { bubbles: true })); });
  }
  function mark(el) {
    el.style.outline = '2px solid #2e7d32';
    el.style.outlineOffset = '1px';
  }
  /// One blur, as when a person leaves the field (a real one when the
  /// field has focus, else a dispatched one), never both.
  function leave(el) {
    var doc = el.ownerDocument;
    if (doc.activeElement === el && el.blur) el.blur();
    else fire(el, ['blur']);
  }
  function jq(el, events) {
    try { if (window.jQuery) events.forEach(function (e) { window.jQuery(el).trigger(e); }); } catch (e) {}
  }
  busy(true);
  try {
  var done = 0;
  for (var n = 0; n < actions.length; n++) {
    var a = actions[n];
    var els = ekFind(a.ref);
    if (!els.length) continue;
    var el = els[0];
    if (a.date && el.matches && el.matches('.mat-datepicker-input, [data-mat-calendar]')) {
      if (el.dataset.ekPrev === undefined) el.dataset.ekPrev = el.value;
      if (await pickMatDate(el, a.date)) { mark(el); done++; }
    } else if (a.text !== undefined) {
      if (el.dataset.ekPrev === undefined) el.dataset.ekPrev = el.value;
      var proto = el.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
      var setter = Object.getOwnPropertyDescriptor(proto, 'value').set;
      el.focus && el.focus();
      setter.call(el, a.text);
      fire(el, ['input', 'change']);
      await settle();
      leave(el);
      await settle();
      mark(el); done++;
    } else if (el.tagName === 'SELECT') {
      if (el.dataset.ekPrev === undefined) el.dataset.ekPrev = String(el.selectedIndex);
      el.selectedIndex = a.option;
      fire(el, ['input', 'change']);
      await settle();
      leave(el);
      await settle();
      jq(el, ['chosen:updated']);
      try { if (window.jQuery && window.jQuery(el).selectpicker) window.jQuery(el).selectpicker('refresh'); } catch (e) {}
      mark(el.nextElementSibling && enhancedSelect(el) ? el.nextElementSibling : el); done++;
    } else if (el.type === 'radio' && els[a.option]) {
      var r = els[a.option];
      if (els[0].dataset.ekPrev === undefined) {
        var was = -1; els.forEach(function (x, i) { if (x.checked) was = i; });
        els[0].dataset.ekPrev = String(was);
      }
      if (!r.checked) r.click();
      r.checked = true;
      fire(r, ['change']);
      await settle();
      mark(r.closest('label') || r.parentElement || r); done++;
    } else {
      // Custom dropdown: open it and click the option.
      var w = widgetOf(el);
      var o = (await openFor(w)).opts[a.option];
      if (!o) { w.close(); continue; }
      o.scrollIntoView && o.scrollIntoView({ block: 'nearest' });
      ['mousedown', 'mouseup'].forEach(function (t) { o.dispatchEvent(new MouseEvent(t, { bubbles: true })); });
      o.click();
      await settle();
      if (w.options().length && el.querySelector('.drop-list, .ng-dropdown-panel')) w.close();
      // Undo can't put a custom dropdown back; it says so instead.
      el.dataset.ekKept = '1';
      mark(el.querySelector('.value-area, .mat-mdc-select-trigger, .mat-select-trigger, .ng-select-container') || el); done++;
    }
    await sleep(0);
  }
  // The last answers (and the token they carry) are in before the student
  // can press the page's own Save / Next.
  await settle(8000);
  return done;
  } finally { busy(false); }
''');

/// Name of the JavaScript channel the watch script reports to.
const watchChannel = 'ExamKitWatch';

/// Installed once per page on official sites. Reports to [watchChannel]:
/// - `{"kind":"answer","field":{…, "value": text or chosen option}}` when
///   the student changes a field themselves (trusted events only, so
///   ExamKit's own fills are never reported), so it can be remembered;
/// - `{"kind":"dom"}` shortly after new content appears (next form step,
///   district options loaded after the state), so it can be filled.
///   Changes ExamKit makes itself (opening dropdowns to read them) don't
///   count.
const watchScript = '''(function () {
  if (window.__ekWatch) return 'ok';
  window.__ekWatch = true;
$_frames
$_helpers
  function send(o) { try { $watchChannel.postMessage(JSON.stringify(o)); } catch (e) {} }
  var skip = /^(hidden|submit|button|reset|image|file|checkbox|password|search|color|range)\$/;
  function describe(el, value, tag, type, label) {
    return { ref: ref(el), tag: tag, type: type, label: label, context: contextOf(el),
             name: clean((el.name || '') + ' ' + (el.id || '')), placeholder: clean(el.placeholder),
             maxLength: el.maxLength > 0 ? el.maxLength : null, value: value };
  }
  function onChange(e) {
    if (!e.isTrusted) return;
    var el = e.target;
    if (!el || !/^(INPUT|SELECT|TEXTAREA)\$/.test(el.tagName)) return;
    var type = (el.type || '').toLowerCase();
    if (skip.test(type)) return;
    if (el.tagName === 'SELECT') {
      var o = el.options[el.selectedIndex];
      send({ kind: 'answer', field: describe(el, o ? clean(o.text) : '', 'select', type, labelOf(el)) });
    } else if (type === 'radio') {
      send({ kind: 'answer', field: describe(el, optionLabel(el), 'radio', 'radio', radioLabel(el)) });
    } else {
      send({ kind: 'answer', field: describe(el, (el.value || '').slice(0, 400), el.tagName.toLowerCase(), type, labelOf(el)) });
    }
  }
  // A choice in a custom dropdown is a click on one of its options.
  function onClick(e) {
    if (!e.isTrusted || !e.target.closest) return;
    var opt = e.target.closest('.drop-list li, mat-option, .ng-option, [role=option]');
    if (!opt) return;
    var doc = opt.ownerDocument;
    var host = opt.closest('app-dropdown, ng-select') ||
      doc.querySelector('mat-select[aria-expanded=true], ng-select.ng-select-opened, [role=combobox][aria-expanded=true]:not(input)');
    if (!host) return;
    send({ kind: 'answer', field: describe(host, clean(opt.textContent), 'select', 'custom', widgetOf(host).label()) });
  }
  var timer = null;
  function onDom(list) {
    if (window.__ekBusy || Date.now() - (window.__ekBusyAt || 0) < 400) return;
    var added = list.some(function (m) { return m.addedNodes && m.addedNodes.length; });
    if (!added) return;
    clearTimeout(timer);
    timer = setTimeout(function () {
      if (!window.__ekBusy) send({ kind: 'dom' });
    }, 700);
  }
  ekDocs().forEach(function (doc) {
    doc.addEventListener('change', onChange, true);
    doc.addEventListener('click', onClick, true);
    if (doc.body) new MutationObserver(onDom).observe(doc.body, { childList: true, subtree: true });
  });
  return 'ok';
})()''';

/// Puts a kit file into a portal file box, as if chosen in the picker
/// (the portal's own upload handler then runs on the change event).
String attachScript(String ref, String fileName, String base64Data) => '''(function (ref, name, data) {
$_frames
  var els = ekFind(ref);
  if (!els.length) return 0;
  var el = els[0];
  var bin = atob(data), bytes = new Uint8Array(bin.length);
  for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  var dt = new DataTransfer();
  dt.items.add(new File([bytes], name, { type: 'image/jpeg', lastModified: Date.now() }));
  el.files = dt.files;
  ['input', 'change'].forEach(function (n) { el.dispatchEvent(new Event(n, { bubbles: true })); });
  var shown = el.offsetParent ? el : (el.closest('label, .form-group, td, div') || el);
  shown.style.outline = '2px solid #2e7d32';
  return el.files.length;
})(${jsonEncode(ref)}, ${jsonEncode(fileName)}, ${jsonEncode(base64Data)})''';

/// Puts back what was in each field before ExamKit filled it. Custom
/// dropdowns keep their choice (only the outline goes). Returns
/// {"undone": n, "kept": custom dropdowns left as chosen}.
const undoScript = '''(function () {
$_frames
  var n = 0, kept = 0;
  ekDocs().forEach(function (doc) {
    var held = doc.querySelectorAll('[data-ek-kept]');
    for (var h = 0; h < held.length; h++) { delete held[h].dataset.ekKept; kept++; }
    var els = doc.querySelectorAll('[data-ek-prev]');
    for (var i = 0; i < els.length; i++) {
      var el = els[i], prev = el.dataset.ekPrev;
      if (el.tagName === 'SELECT') el.selectedIndex = parseInt(prev, 10);
      else if (el.type === 'radio') {
        var group = doc.querySelectorAll('[data-examkit-id="' + el.getAttribute('data-examkit-id') + '"]');
        for (var j = 0; j < group.length; j++) {
          group[j].checked = j === parseInt(prev, 10);
          var lab = group[j].closest('label') || group[j].parentElement || group[j];
          lab.style.outline = '';
        }
      } else {
        Object.getOwnPropertyDescriptor(el.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype, 'value').set.call(el, prev);
      }
      ['input', 'change'].forEach(function (e) { el.dispatchEvent(new Event(e, { bubbles: true })); });
      el.style.outline = '';
      delete el.dataset.ekPrev;
      n++;
    }
    var marked = doc.querySelectorAll('app-dropdown .value-area, .mat-mdc-select-trigger, .mat-select-trigger, .ng-select-container, [role=combobox]');
    for (var k = 0; k < marked.length; k++) marked[k].style.outline = '';
  });
  return JSON.stringify({ undone: n, kept: kept });
})()''';

/// WebView results arrive JSON-encoded, sometimes twice (Android wraps
/// strings in quotes).
Object? decodeJsResult(Object? raw) {
  Object? v = raw;
  for (var i = 0; i < 2 && v is String; i++) {
    try {
      v = jsonDecode(v);
    } catch (_) {
      break;
    }
  }
  return v;
}
