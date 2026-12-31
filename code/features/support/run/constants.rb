module DudeGrammar
  module Constants
    ANSI = /\e\[[\d;]*m/
    ROOT = File.expand_path('../../..', __dir__)
  end
end
