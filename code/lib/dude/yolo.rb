module Dude
  class Yolo
    def agents(*args)
      system('claude', 'agents', '--dangerously-skip-permissions', *args)
    end
  end
end
