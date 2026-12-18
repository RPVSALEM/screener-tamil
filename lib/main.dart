import 'package:flutter/material.dart';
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
  function walk(n) {
    if (n.nodeType === 3) {
      var v = tr(n.nodeValue);
      if (v !== n.nodeValue) n.nodeValue = v;
    } else if (n.nodeType === 1) {
      var tag = n.tagName;
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'INPUT' || tag === 'TEXTAREA') return;
      for (var c = n.firstChild; c; c = c.nextSibling) walk(c);
    }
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

  @override
  void initState() {
    super.initState();
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => setState(() => progress = p),
        onPageFinished: (_) => c.runJavaScript(kTamilJs),
      ))
      ..loadRequest(Uri.parse('https://www.screener.in/login/'));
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
