module Dude
  class Compact
    module Prompt
      PROMPT = "Clean these messages. Remove swearing and useless asks " \
               "(insults with no content, 'wake up', a bare '?', 'Read " \
               "your previous response.', 'KLD: TL;DR.', 'Then what " \
               "sense does this make?', 'Ok, too much.'). Drop such an " \
               "ask: reply with an empty text for it. Fix speech-to-text " \
               "spelling. Keep each message's meaning. The Local block is " \
               "the silo's CLAUDE.local.md. Each input line is N TAB " \
               "message, N the ask's index. R = a spec, a rule, or an order " \
               "that must still hold after this session. A question is " \
               "never R. A one-off chat line is never R. R examples: 'Never " \
               "run it unless this specific moment needs it.' 'PR 4 must " \
               "not have PR 3 content in it.' Not R: 'You are the brains.' " \
               "'Benito is the critic. What is hard to understand?' Mark R " \
               "when the human states a ruling or spec that the Local does " \
               "not have yet, else " \
               "mark -. Reply with the same N TAB R or - TAB cleaned " \
               "message for each line. Then reply the line === LOCAL === " \
               "and only the edits to the CLAUDE.local.md, one per line: " \
               "CUT <exact existing line> for each line that is stale, " \
               "replaced by a newer ruling, or done; ADD N for each new " \
               "ruling or spec marked R, N the ask's index. RILEY N when " \
               "ask N sets a new riley (the human says 'riley', or clearly " \
               "names the one main thing to work on). RILEY+ N when ask N " \
               "adds an order to the current riley. At most one RILEY " \
               "line. Asks without a riley give no RILEY line. Output " \
               "nothing else after the marker."
    end
  end
end
