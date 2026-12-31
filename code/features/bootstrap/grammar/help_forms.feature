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
      dude ls rm N...  # Take the rows with these numbers off the list
      """

  Scenario: Help of loops gives its line, then the form that removes loops
    * > dude help loops
      """
      dude loops          # List the dudes with a loop
      dude loops rm N...  # Remove the loops with these numbers
      """

  Scenario: Help of todos gives its line, then the forms that cut and set items
    * > dude help todos
      """
      dude [NAME] todos       # Print the todos of a dude
      dude todos rm N...      # Cut the items with these numbers
      dude todos set N WORDS  # Change the words of the item with that number
      """
