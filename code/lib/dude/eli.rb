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
      out, err, status = Open3.capture3('eli', *args)
      return out.lines(chomp: true) if [0, 1].include?(status.exitstatus)

      ["eli: #{err.strip}"]
    rescue Errno::ENOENT
      ['eli: not found']
    end

    private_class_method :run_eli
  end
end
