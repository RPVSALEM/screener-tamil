import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MyApp());

const String kTamilJs = r'''
(function () {
  var G = {
    "Market Cap": "சந்தை மதிப்பு",
    "Current Price": "தற்போதைய விலை",
    "High / Low": "உயர்வு / தாழ்வு",
    "Stock P/E": "பங்கு P/E",
    "Book Value": "புத்தக மதிப்பு",
    "Dividend Yield": "ஈவுத்தொகை வருவாய்",
    "ROCE": "ROCE (மூலதன வருவாய்)",
    "ROE": "ROE (பங்குதாரர் வருவாய்)",
    "Face Value": "முக மதிப்பு",
    "Pros": "நல்லவை",
    "Cons": "குறைகள்",
    "Peer comparison": "போட்டி நிறுவன ஒப்பீடு",
    "Quarterly Results": "காலாண்டு முடிவுகள்",
    "Profit & Loss": "இலாப நட்டக் கணக்கு",
    "Balance Sheet": "இருப்புநிலைக் குறிப்பு",
    "Cash Flows": "பணப் புழக்கம்",
    "Ratios": "விகிதங்கள்",
    "Shareholding Pattern": "பங்குதாரர் அமைப்பு",
    "Promoters": "முதலீட்டு நிறுவனர்கள்",
    "Promoter": "நிறுவனர்",
    "FIIs": "வெளிநாட்டு நிறுவன முதலீட்டாளர்கள்",
    "DIIs": "உள்நாட்டு நிறுவன முதலீட்டாளர்கள்",
    "Public": "பொதுமக்கள்",
    "Sales": "விற்பனை",
    "Expenses": "செலவுகள்",
    "Operating Profit": "செயல்பாட்டு இலாபம்",
    "OPM %": "இலாப விகிதம் %",
    "Other Income": "பிற வருமானம்",
    "Interest": "வட்டி",
    "Depreciation": "தேய்மானம்",
    "Profit before tax": "வரிக்கு முந்தைய இலாபம்",
    "Tax %": "வரி %",
    "Net Profit": "நிகர இலாபம்",
    "EPS in Rs": "ஒரு பங்கு வருவாய் (ரூ)",
    "Dividend Payout %": "ஈவுத்தொகை வழங்கல் %",
    "Compounded Sales Growth": "விற்பனை வளர்ச்சி",
    "Compounded Profit Growth": "இலாப வளர்ச்சி",
    "Stock Price CAGR": "பங்கு விலை வளர்ச்சி",
    "Return on Equity": "பங்கு மூலதன வருவாய்",
    "Share Capital": "பங்கு மூலதனம்",
    "Reserves": "சேமிப்புகள்",
    "Borrowings": "கடன்கள்",
    "Other Liabilities": "பிற பொறுப்புகள்",
    "Total Liabilities": "மொத்த பொறுப்புகள்",
    "Fixed Assets": "நிலையான சொத்துகள்",
    "Total Assets": "மொத்த சொத்துகள்",
    "Debtor Days": "கடனாளி நாட்கள்",
    "Inventory Days": "சரக்கு நாட்கள்",
    "Cash Conversion Cycle": "பணமாக்கல் சுழற்சி",
    "Working Capital Days": "இயங்கு மூலதன நாட்கள்",
    "Search": "தேடு",
    "Login": "உள்நுழை",
    "Logout": "வெளியேறு",
    "Screens": "திரைகள்",
    "Tools": "கருவிகள்",
    "Watchlist": "கண்காணிப்புப் பட்டியல்",
    "Export to Excel": "Excel-க்கு ஏற்றுமதி",
    "Add to watchlist": "பட்டியலில் சேர்",
    "Consolidated": "ஒருங்கிணைந்த",
    "Standalone": "தனி",
    "About": "பற்றி",
    "Mar": "மார்", "Jun": "ஜூன்", "Sep": "செப்", "Dec": "டிச"
  };
  var keys = Object.keys(G).sort(function (a, b) { return b.length - a.length; });
  var SKIP = {SCRIPT:1,STYLE:1,INPUT:1,TEXTAREA:1,NOSCRIPT:1,CODE:1,PRE:1,SVG:1,SELECT:1,OPTION:1};
  var INLINE = {B:1,STRONG:1,I:1,EM:1,A:1,SUP:1,SUB:1,U:1,SMALL:1,BR:1,MARK:1};
  var PARA = {P:1,LI:1,DIV:1,TD:1};
  var done = new WeakMap();
  var pending = {};
  var results = {};
  var sent = {};
  var queue = [];
  var timer = null;

  function needs(s) {
    if (!/[A-Za-z]{3,}/.test(s)) return false;
    if (s.indexOf('://') !== -1 || s.indexOf('@') !== -1) return false;
    return true;
  }
  function tr(s) {
    var t = s.trim();
    if (!t) return s;
    if (G[t]) return s.replace(t, G[t]);
    for (var i = 0; i < keys.length; i++) {
      if (keys[i].length > 4 && s.indexOf(keys[i]) !== -1) {
        s = s.split(keys[i]).join(G[keys[i]]);
      }
    }
    return s;
  }
  function wrap(raw, tamil) {
    var lead = raw.match(/^\s*/)[0];
    var trail = raw.match(/\s*$/)[0];
    return lead + tamil + trail;
  }
  function isPara(el) {
    if (!PARA[el.tagName]) return false;
    var txt = el.textContent || '';
    if (txt.length < 80) return false;
    if ((txt.match(/\s+/g) || []).length < 11) return false;
    var own = 0, hasInline = false;
    for (var c = el.firstChild; c; c = c.nextSibling) {
      if (c.nodeType === 3) { own += c.nodeValue.trim().length; }
      else if (c.nodeType === 1) {
        if (!INLINE[c.tagName]) return false;
        hasInline = true;
      }
    }
    return own >= 20 && hasInline;
  }
  function enqueue(key, target, raw, isEl) {
    if (results[key]) { applyOne({t: target, raw: raw, el: isEl}, results[key]); return; }
    if (!pending[key]) pending[key] = [];
    pending[key].push({t: target, raw: raw, el: isEl});
    if (!sent[key]) { sent[key] = 1; queue.push(key); }
    if (!timer) timer = setTimeout(flush, 400);
  }
  function flush() {
    timer = null;
    while (queue.length) {
      var batch = queue.splice(0, 25);
      TamilBridge.postMessage(JSON.stringify(batch));
    }
  }
  function applyOne(item, tamil) {
    var t = item.t;
    if (item.el) {
      if ((t.textContent || '').trim().replace(/\s+/g, ' ') !== item.raw) return;
      t.textContent = tamil;
      t.__tdone = 1;
    } else {
      if (t.nodeValue !== item.raw) return;
      var v = wrap(item.raw, tamil);
      t.nodeValue = v;
      done.set(t, v);
    }
  }
  window.__tamilApply = function (json) {
    var m = JSON.parse(json);
    var ok = m.ok || {};
    for (var k in ok) {
      results[k] = ok[k];
      var list = pending[k] || [];
      for (var i = 0; i < list.length; i++) applyOne(list[i], ok[k]);
      delete pending[k];
    }
    var fail = m.fail || [];
    for (var j = 0; j < fail.length; j++) { delete sent[fail[j]]; delete pending[fail[j]]; }
  };
  function textNode(n) {
    var cur = n.nodeValue;
    if (done.get(n) === cur) return;
    var v = tr(cur);
    if (v !== cur) { n.nodeValue = v; cur = v; }
    if (needs(cur)) {
      var key = cur.trim().replace(/\s+/g, ' ');
      done.set(n, cur);
      enqueue(key, n, cur, false);
    } else {
      done.set(n, cur);
    }
  }
  function walk(n) {
    if (n.nodeType === 3) { textNode(n); return; }
    if (n.nodeType !== 1 || SKIP[n.tagName] || n.__tdone) return;
    if (isPara(n)) {
      var key = (n.textContent || '').trim().replace(/\s+/g, ' ');
      if (needs(key)) { n.__tdone = 1; enqueue(key, n, key, true); return; }
    }
    for (var c = n.firstChild; c; c = c.nextSibling) walk(c);
  }
  walk(document.body);
  if (!window.__tamilObs) {
    var busy = false;
    window.__tamilObs = new MutationObserver(function () {
      if (busy) return;
      busy = true;
      setTimeout(function () { walk(document.body); busy = false; }, 300);
    });
    window.__tamilObs.observe(document.body, { childList: true, subtree: true, characterData: true });
  }
})();
''';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Screener Tamil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final WebViewController c;
  int progress = 0;
  final Map<String, String> cache = {};
  SharedPreferences? prefs;
  Timer? saveTimer;

  @override
  void initState() {
    super.initState();
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('TamilBridge',
          onMessageReceived: (m) => handle(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => setState(() => progress = p),
        onPageFinished: (_) => c.runJavaScript(kTamilJs),
      ));
    start();
  }

  Future<void> start() async {
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = prefs!.getString('tcache');
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        m.forEach((k, v) => cache[k] = v as String);
      }
    } catch (_) {}
    c.loadRequest(Uri.parse('https://www.screener.in/login/'));
  }

  void scheduleSave() {
    saveTimer?.cancel();
    saveTimer = Timer(const Duration(seconds: 3), () {
      try {
        while (cache.length > 4000) {
          cache.remove(cache.keys.first);
        }
        prefs?.setString('tcache', jsonEncode(cache));
      } catch (_) {}
    });
  }

  Future<String?> googleTranslate(String text) async {
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single',
        {'client': 'gtx', 'sl': 'en', 'tl': 'ta', 'dt': 't', 'q': text});
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'Mozilla/5.0');
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final j = jsonDecode(body);
      final sb = StringBuffer();
      for (final seg in j[0]) {
        if (seg[0] != null) sb.write(seg[0]);
      }
      return sb.toString();
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  // நீளமான பத்திகளை வாக்கிய எல்லையில் பிரித்து மொழிபெயர்க்கிறது
  Future<String?> translateLong(String text) async {
    if (text.length <= 1000) return googleTranslate(text);
    final parts = <String>[];
    var cur = StringBuffer();
    for (final sentence in text.split(RegExp(r'(?<=[.!?])\s+'))) {
      if (cur.length + sentence.length > 1000 && cur.isNotEmpty) {
        parts.add(cur.toString());
        cur = StringBuffer();
      }
      if (cur.isNotEmpty) cur.write(' ');
      cur.write(sentence);
    }
    if (cur.isNotEmpty) parts.add(cur.toString());
    final out = <String>[];
    for (final p in parts) {
      final t = await googleTranslate(p);
      if (t == null) return null;
      out.add(t);
    }
    return out.join(' ');
  }

  Future<void> handle(String msg) async {
    final keys = (jsonDecode(msg) as List).cast<String>();
    final ok = <String, String>{};
    final fail = <String>[];
    var i = 0;
    Future<void> worker() async {
      while (i < keys.length) {
        final k = keys[i++];
        var t = cache[k];
        t ??= await translateLong(k);
        if (t == null || t.isEmpty) {
          fail.add(k);
        } else {
          cache[k] = t;
          ok[k] = t;
        }
      }
    }

    await Future.wait(List.generate(4, (_) => worker()));
    scheduleSave();
    final payload = jsonEncode(jsonEncode({'ok': ok, 'fail': fail}));
    c.runJavaScript('window.__tamilApply($payload)');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (await c.canGoBack()) {
          c.goBack();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (progress < 100) LinearProgressIndicator(value: progress / 100),
              Expanded(child: WebViewWidget(controller: c)),
            ],
          ),
        ),
      ),
    );
  }
}
