@roster:finches
Feature: Help of fork, pomo and new shows their forms under the line

  Scenario: Help of fork gives its line, then one line for each form
    * > dude help fork
      """
      dude fork NAME [COMMAND]   # Show the forks with that name
      dude fork NAME on          # Start a fork with its session
      dude fork NAME off         # Stop a fork and keep its session
      dude fork NAME mv NEW      # Make a fork a dude with a new name
      dude fork NAME mv dom DOM  # Move a fork to another dom
      dude fork NAME color blue  # Set the color of a fork
      dude fork NAME rm          # Move a fork to /tmp
      """

  Scenario: Help of pomo gives its line, then one line for each form
    * > dude help pomo
      """
      dude pomo [PHASE]            # Start the timer: work, break, long break; -sound -msg
      dude pomo                    # Start 25 min of work
      dude pomo break              # Start 5 min of break
      dude pomo long break         # Start 15 min of long break
      dude pomo break -sound -msg  # Start a break, no sound or message
      """

  Scenario: Help of new gives its line, then one line for each form
    * > dude help new
      """
      dude new [NAME] [color COLOR]  # Make a dude in this folder and start him
      dude new                       # Make a dude named dude
      dude new NAME                  # Make a dude with that name
      dude new NAME color blue       # Make a dude in one color
      dude new solo NAME dom DOM     # Make a solo dude in a dom
      dude new dom NAME EMOJI        # Make a dom with an icon
      dude new dom NAME ⑂ FORK       # Make a dom for a fork
      dude new fork NAME             # Make a fork of this dude
      """

  Scenario: Help of ls gives its line, then the form that takes rows off
    * > dude help ls
      """
      dude ls          # List your dudes
      dude ls rm N...  # Remove these dudes, take plain sessions off the list
      """

  Scenario: Help of loops gives its line, then the form that removes loops
    * > dude help loops
      """
      dude loops          # List the dudes with a loop
      dude loops rm N...  # Remove the loops with these numbers
      dude loops off      # Remove all loops
      """

  Scenario: Help of todos gives its line, then the forms that cut and set items
    * > dude help todos
      """
      dude [NAME] todos       # Print the todos of a dude
      dude todos rm N...      # Cut the items with these numbers
      dude todos set N WORDS  # Change the words of the item with that number
      """

  Scenario: Help of bar gives its line, then the forms that sort the pieces
    * > dude help bar
      | dude bar [PIECE...] [on\|off] |
      | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
      | on and off switch it |
      | dude bar sort                 # Reset the order of the pieces, then list them |
      | dude bar sort PIECE...        # Put these pieces first, then list them |
      | dude bar account ICON         # Set the icon of your account |

  Scenario: Help of dom gives its line, then the form that sorts the dudes
    * > dude help dom
      """
      dude dom NAME [COMMAND]  # List the dudes of a dom
      dude dom NAME sort       # Sort the dudes of a dom, the don first
      dude dom [NAME] mv PATH  # Point a dom to another folder
      """

  Scenario: Help of timeout gives its line, then the forms that reset and clear the limit
    * > dude help timeout
      """
      dude [NAME] timeout [MINUTES]  # Show or set the time limit of a minion
      dude timeout off               # Set the default limit back to 5 minutes
      dude NAME timeout off          # Clear the time limit of that dude
      dude dom NAME timeout off      # Clear the time limit of that dom
      """

  Scenario: Help of nags gives its line, then the form that clears nags
    * > dude help nags
      """
      dude nags [MESSAGE]  # List the dudes that wait for you
      dude nags rm N...    # Clear the nags with these numbers
      dude nags off        # Clear all nags but those that wait on a prompt
      """

  Scenario: Help of plans gives its line, then the form that cuts items
    * > dude help plans
      """
      dude [NAME] plans   # Print the plans of a dude
      dude plans rm N...  # Cut the items with these numbers
      """

  Scenario: Help of rules gives its line, then the form that cuts items
    * > dude help rules
      """
      dude [NAME] rules   # Print the rules of a dude
      dude rules rm N...  # Cut the items with these numbers
      """

  Scenario: Help of color gives its line, then the form that sets the color back
    * > dude help color
      """
      dude [NAME] color [COLOR]  # Show or set the color of a dude
      dude color default         # Set your color back to default
      """

  Scenario: Help of mv gives its line, then the form that moves to another dom
    * > dude help mv
      """
      dude NAME mv NEW      # Give a dude a new name
      dude NAME mv dom DOM  # Move a dude to another dom
      """

  Scenario: Help of migos gives its line, then the form that sets them
    * > dude help migos
      """
      dude migos                # Show your migos
      dude migos set NAME NAME  # Set your migos
      """
