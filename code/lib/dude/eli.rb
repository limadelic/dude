require 'stringio'
require_relative 'homes'
require_relative 'terminal'

module Dude
  def self.eli = Eli

  class Eli
    def self.argv(file, word)
      ['local', *word, file]
    end

    def self.lint(argv)
      require 'eli'
      ::Eli::CLI.new(argv).run
    end

    def self.sections(name)
      require 'eli/template'
      ::Eli::Template.sections(name)
    end

    def self.local(argv)
      out = StringIO.new
      code = Terminal.swap(out) { lint(argv) }
      Terminal.print Homes.tilde(out.string)
      code
    end

    def self.check(argv)
      code, out, err = run(argv)
      return [] if code.zero?

      hits = Homes.tilde(out).lines(chomp: true)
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
