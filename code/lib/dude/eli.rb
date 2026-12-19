require 'open3'

module Dude
  class Eli
    def self.rules(profile)
      run_eli('--rules', profile) do |out, err, status|
        next out.lines(chomp: true) if (0..1).cover?(status.exitstatus)

        [reason(err, status)]
      end
    end

    def self.check(profile, file)
      run_eli('--profile', profile, file) do |out, err, status|
        next [] if status.exitstatus == 0

        hits = out.lines(chomp: true)
        status.exitstatus == 1 && hits.any? ? hits : [reason(err, status)]
      end
    end

    def self.run_eli(*args)
      yield(*Open3.capture3('eli', *args))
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
