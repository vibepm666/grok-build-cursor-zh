/* Cursor Agent (molten) 局部补充汉化：只处理词典命中的短界面文案，不改聊天正文与代码块 */
(function () {
    'use strict';
    if (window.__CURSOR_MOLTEN_ZH_LOADED__) return;
    window.__CURSOR_MOLTEN_ZH_LOADED__ = true;

    var DICT = /*__MOLTEN_DICT__*/;
    var PATTERNS = /*__MOLTEN_PATTERNS__*/;

    function inProtectedContext(el) {
        if (!el || !el.closest) return false;
        try {
            return !!el.closest('script,style,code,pre,textarea,input,[contenteditable="true"],[contenteditable=""],[data-lexical-editor],.ProseMirror,.markdown,.markdown-body');
        } catch (e) {
            return false;
        }
    }

    function translateTrimmed(trimmed) {
        if (!trimmed || /[\u4e00-\u9fff]/.test(trimmed)) return null;
        if (Object.prototype.hasOwnProperty.call(DICT, trimmed)) {
            var v = DICT[trimmed];
            return v && v !== trimmed ? v : null;
        }
        for (var i = 0; i < PATTERNS.length; i++) {
            var p = PATTERNS[i];
            var re = new RegExp(p.regex, p.flags || '');
            if (re.test(trimmed)) {
                var out = trimmed.replace(re, p.replace);
                if (out && out !== trimmed) return out;
            }
        }
        return null;
    }

    function translateTextNode(node) {
        if (!node || node.nodeType !== 3) return;
        var raw = node.nodeValue || '';
        var trimmed = raw.trim();
        if (!trimmed) return;
        if (inProtectedContext(node.parentElement)) return;
        var out = translateTrimmed(trimmed);
        if (out === null) return;
        var lead = raw.match(/^\s*/)[0];
        var trail = raw.match(/\s*$/)[0];
        var next = lead + out + trail;
        if (next !== raw) node.nodeValue = next;
    }

    function translateAttrs(el) {
        if (!el || el.nodeType !== 1 || inProtectedContext(el)) return;
        var names = ['title', 'aria-label', 'placeholder'];
        for (var i = 0; i < names.length; i++) {
            var name = names[i];
            var raw = el.getAttribute && el.getAttribute(name);
            if (!raw) continue;
            var out = translateTrimmed(String(raw).trim());
            if (out !== null) el.setAttribute(name, out);
        }
    }

    function translateTitle() {
        try {
            var raw = document.title;
            if (!raw) return;
            var out = translateTrimmed(String(raw).trim());
            if (out !== null) document.title = out;
        } catch (e) {}
    }

    function walk(root) {
        if (!root) return;
        if (root.nodeType === 3) { translateTextNode(root); return; }
        if (root.nodeType !== 1 && root.nodeType !== 9 && root.nodeType !== 11) return;
        if (root.nodeType === 1) translateAttrs(root);
        var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT, null);
        var n;
        while ((n = walker.nextNode())) {
            if (n.nodeType === 3) translateTextNode(n);
            else translateAttrs(n);
        }
    }

    function start() {
        if (!document.documentElement) {
            setTimeout(start, 20);
            return;
        }
        walk(document.documentElement);
        translateTitle();
        var mo = new MutationObserver(function (muts) {
            for (var i = 0; i < muts.length; i++) {
                var m = muts[i];
                if (m.type === 'characterData') {
                    translateTextNode(m.target);
                    translateTitle();
                } else if (m.type === 'attributes') {
                    translateAttrs(m.target);
                } else if (m.addedNodes) {
                    for (var j = 0; j < m.addedNodes.length; j++) walk(m.addedNodes[j]);
                    translateTitle();
                }
            }
        });
        mo.observe(document.documentElement, {
            childList: true,
            subtree: true,
            characterData: true,
            attributes: true,
            attributeFilter: ['title', 'aria-label', 'placeholder']
        });
        // 兜底低频重扫（部分弹层在动画/异步后挂载）
        setInterval(function () { walk(document.body); translateTitle(); }, 2500);
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', start, { once: true });
    } else {
        start();
    }
})();
