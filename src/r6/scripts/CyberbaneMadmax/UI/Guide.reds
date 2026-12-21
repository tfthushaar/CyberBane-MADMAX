module CyberbaneMadmax

// MADMAX's chapter of the guide on Cyberbane's Hub (API level 8): a page for each part, with a button to its card where it
// has one and the card is on the Hub. Cyberbane keeps the pages for the session, so they go in at every start. The words
// are in English.reds (DefineGuide).
public func MMGuide(game: GameInstance) -> Void {
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Nations", n"CyberbaneMadmax-Guide-Nations-Text", n"MMNations");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Icarus", n"CyberbaneMadmax-Guide-Icarus-Text", n"");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Work", n"CyberbaneMadmax-Guide-Work-Text", n"MMRoad");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Code", n"CyberbaneMadmax-Guide-Code-Text", n"MMRoad");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Fire", n"CyberbaneMadmax-Guide-Fire-Text", n"");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Road", n"CyberbaneMadmax-Guide-Road-Text", n"");
  MMGuidePage(game, n"CyberbaneMadmax-Guide-Relay", n"CyberbaneMadmax-Guide-Relay-Text", n"");
}
