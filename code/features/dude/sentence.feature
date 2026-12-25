Feature: What a dude sentence says

  Scenario: Filters alone list the set
    * these sentences read as
      | sentence          | filters             | command | words |
      | ls             | ls               | list    |       |
      | dom fig forks     | dom fig, forks      | list    |       |
      | forks dom fig     | forks, dom fig      | list    |       |
      | ls -color      | ls, -color       | list    |       |
      | ls color forks | ls, color, forks | list    |       |

  Scenario: A command acts on the set, and can come before or after it
    * these sentences read as
      | sentence                      | filters              | command | words             |
      | dom fig on                    | dom fig              | on      |                   |
      | on dom fig                    | dom fig              | on      |                   |
      | dom fig -forks off            | dom fig, -forks      | off     |                   |
      | dom fig nags forks off        | dom fig, nags, forks | off     |                   |
      | nags off                      | nags                 | off     |                   |
      | @ otter rm                 | @ otter           | rm      |                   |
      | dom fig forks rm              | dom fig, forks       | rm      |                   |
      | fork wren ⑂ feat off          | fork wren ⑂ feat     | off     |                   |
      | loops rm 1 3 4                | loops                | rm      | 1 3 4             |
      | @ otter -rm                | @ otter           | -rm     |                   |
      | dom fig sort                  | dom fig              | sort    |                   |
      | dom fig eli                   | dom fig              | eli     |                   |
      | idols *wren* color green      | idols, *wren*        | color   | green             |
      | ls -color color green      | ls, -color        | color   | green             |
      | @ wren mv plum             | @ wren            | mv      | plum              |
      | forks d* mv dom fig fork feat | forks, d*            | mv      | dom fig fork feat |
      | @ wren mv dom fig          | @ wren            | mv      | dom fig           |

  Scenario: New makes a silo, a fork or a dom
    * these sentences read as
      | sentence                 | filters    | command | words      |
      | new solo robin dom fig   | dom fig    | new     | solo robin |
      | dom fig new solo robin   | dom fig    | new     | solo robin |
      | new fork feat @ otter | @ otter | new     | fork feat  |
      | @ otter new fork feat | @ otter | new     | fork feat  |
      | new dom zulu 🦓           |            | new     | dom zulu 🦓 |
      | new solo robin dom fig color orange        | dom fig | new | solo robin color orange |
      | new solo robin color orange dom fig        | dom fig | new | solo robin color orange |
      | dom fig new solo robin color orange        | dom fig | new | solo robin color orange |

  Scenario: Words that are no full command are a message
    * these sentences read as
      | sentence                              | filters          | command | words                            |
      | nags on it                            | nags             | message | on it                            |
      | nags I just logged in again, continue | nags             | message | I just logged in again, continue |
      | dom fig off please                    | dom fig          | message | off please                       |
      | @ wren ⑂ feat hi there             | @ wren ⑂ feat | message | hi there                         |
      | dom fig robin new solo                | dom fig          | message | robin new solo                   |
