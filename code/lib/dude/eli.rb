require 'stringio'
require_relative 'homes'
require_relative 'linter'

module Dude
  class Eli
    def self.argv(file, word)
      ['local', *word, file]
    end

    def self.local(argv, linter = Linter)
      out = StringIO.new
      code = swap(out, $stderr) { linter.run(argv) }
      $stdout.print Homes.tilde(out.string)
      code
    end

    def self.check(argv, linter = Linter)
      code, out, err = run(argv, linter)
      return [] if code.zero?

      hits = Homes.tilde(out).lines(chomp: true)
      code == 1 && hits.any? ? hits : [reason(err, code)]
    end

    def self.run(argv, linter)
      out, err = StringIO.new, StringIO.new
      [swap(out, err) { linter.run(argv) }, out.string, err.string]
    rescue StandardError => e
      [2, '', e.message]
    end

    def self.swap(out, err)
      saved = [$stdout, $stderr]
      $stdout, $stderr = out, err
      yield
    ensure
      $stdout, $stderr = saved
    end

    def self.reason(err, code)
      "eli: #{err.strip.empty? ? "exit #{code}" : err.strip}"
    end

    private_class_method :run, :swap, :reason
  end
end
