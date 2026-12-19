@roster:merging
Feature: New words go into the local after a compaction

  Scenario: The minion gets the order to merge the new words, as they were typed
    * > dude local <<< '{"session_id":"sid-reef-new","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-new.jsonl'"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
      | Your minion merges these new words into your local now. | Keep every ruling that they do not end. |
      | Then run `eli | reef/.claude/silos/sage/CLAUDE.local.md` until it passes. |
      | Jan 5 |  |
      | paint the bote green |  |

  Scenario: With no new words there is no merge order
    * > dude local <<< '{"session_id":"sid-reef-old","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-old.jsonl'"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
      | (Your minion merges these new words into your local now.) |  |

  Scenario: The same words come one time
    * > dude local <<< '{"session_id":"sid-reef-new","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-new.jsonl'"}'
      | Your minion merges these new words into your local now. |  |
      | paint the bote green |  |
    * > dude local <<< '{"session_id":"sid-reef-new","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-new.jsonl'"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
      | (Your minion merges these new words into your local now.) |  |

  Scenario: Only the words after the last merge come
    * > dude local <<< '{"session_id":"sid-reef-merged","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-merged.jsonl'"}'
      | Your minion merges these new words into your local now. |  |
      | sale at nune |  |
      | (paint the bote green) |  |

  Scenario: Words that no human typed give no merge order
    * > dude local <<< '{"session_id":"sid-reef-programs","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-programs.jsonl'"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
      | (Your minion merges these new words into your local now.) |  |

  Scenario: A command comes only with words after it, as it was typed
    * > dude local <<< '{"session_id":"sid-reef-command","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-command.jsonl'"}'
      | Your minion merges these new words into your local now. |  |
      | /loop 30 mins chek the tide |  |
      | (/compact) |  |

  Scenario: A bad local gets the fix order and the merge order, and stays the same
    * the local "dune/.claude/silos/sage/CLAUDE.local.md" is saved
    * the model replies
      | 1 - Keep the notes short. |
      | 2 R Paint the boat green. |
      | === LOCAL === |
      | ADD boat: green |
      | CUT - tone: plain words since Dec 2 |
      | RILEY 2 |
    * > dude local <<< '{"session_id":"sid-dune-new","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/dune/sid-dune-new.jsonl'"}'
      | Fix your local now. |  |
      | Your minion merges these new words into your local now. |  |
      | Then run `eli | /dune/.claude/silos/sage/CLAUDE.local.md` until it passes. |
      | paint the bote green |  |
    * the local "dune/.claude/silos/sage/CLAUDE.local.md" is unchanged

  Scenario: The riley comes as it stands in the local
    * > dude local <<< '{"session_id":"sid-bay-riley","cwd":"'$HOME/bay/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/bay/sid-bay-riley.jsonl'"}'
      | Your local: | bay/.claude/silos/sage/CLAUDE.local.md |
      | "Make the blue button work. Then show it to me." |  |
      | button color: blue, not green |  |

