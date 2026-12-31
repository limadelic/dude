require 'stringio'
require_relative 'env'
require_relative 'terminal'
require_relative 'claude/agents'

module Dude
  class Eli
    include Claude

    def self.argv(file, word)
      ['local', *word, file]
    end

    def self.lint(argv)
      linter.lint(argv)
    end

    def self.sections
      require_relative 'claude/titles'
      Titles.names
    end

    def self.numbered?(name)
      require_relative 'claude/titles'
      Titles.numbered?(name)
    end

    def self.linter
      require_relative 'claude/linter'
      Linter
    end

    private_class_method :linter

    def self.local(argv)
      out = StringIO.new
      code = Terminal.swap(out) { lint(argv) }
      Terminal.print Env.tilde(out.string)
      code
    end

    def self.check(argv)
      code, out, err = run(argv)
      return [] if code.zero?

      hits = Env.tilde(out).lines(chomp: true)
      code == 1 && hits.any? ? hits : [reason(err, code)]
    end

    def self.run(argv)
      out, err = StringIO.new, StringIO.new
      [Terminal.swap(out, err) { lint(argv) }, out.string, err.string]
    rescue StandardError => e
      [2, '', e.message]
    end

    def self.reason(err, code)
      "eli: #{err.strip.empty? ? "exit #{code}" : err.strip}"
    end

    private_class_method :run, :reason
  end
end
