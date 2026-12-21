require 'open3'

module Dude
  class Eli
    def self.argv(file, word)
      ['eli', 'local', *word, file]
    end

    def self.check(argv)
      run_eli(argv) do |out, err, status|
        next [] if status.exitstatus == 0

        hits = out.lines(chomp: true)
        status.exitstatus == 1 && hits.any? ? hits : [reason(err, status)]
      end
    end

    def self.run_eli(argv)
      yield(*Open3.capture3(*argv))
    rescue Errno::ENOENT
      ['eli: not found']
    rescue SystemCallError => e
      ["eli: #{e.message}"]
    end

    def self.reason(err, status)
      "eli: #{err.strip.empty? ? status.to_s : err.strip}"
    end

    private_class_method :run_eli, :reason
  end
end
