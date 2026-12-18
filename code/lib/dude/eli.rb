require 'open3'

module Dude
  class Eli
    def self.rules(profile)
      run_eli('--rules', profile)
    end

    def self.check(profile, file)
      run_eli('--profile', profile, file)
    end

    def self.run_eli(*args)
      capture(*args)
    rescue Errno::ENOENT
      ['eli: not found']
    rescue SystemCallError => e
      ["eli: #{e.message}"]
    end

    def self.capture(*args)
      out, err, status = Open3.capture3('eli', *args)
      return out.lines(chomp: true) if [0, 1].include?(status.exitstatus)

      ["eli: #{reason(err, status)}"]
    end

    def self.reason(err, status)
      err.strip.empty? ? status.to_s : err.strip
    end

    private_class_method :run_eli, :capture, :reason
  end
end
