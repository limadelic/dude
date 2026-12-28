require 'forwardable'
require 'json'
require 'fileutils'

module Dude
  module Files
    extend SingleForwardable

    def_delegators :File,
      :read, :binread, :readlines, :foreach, :open, :write,
      :binwrite, :delete, :rename, :chmod, :symlink, :readlink,
      :realpath, :realdirpath, :exist?, :file?, :symlink?,
      :executable?, :readable?, :writable?, :identical?,
      :stat, :lstat, :size, :mtime
    def_delegators :Dir, :glob, :children, :empty?, :rmdir
    def_delegators :FileUtils, :mkdir_p, :mv, :cp, :rm_rf
    def_delegator :Dir, :exist?, :directory?

    def self.mktmpdir(...)
      require 'tmpdir'
      Dir.mktmpdir(...)
    end

    def self.tempfile(...)
      require 'tempfile'
      Tempfile.create(...)
    end

    def self.find(...)
      require 'find'
      Find.find(...)
    end

    def self.here
      require 'pathname'
      Pathname.pwd
    end

    def self.found(path, **options)
      read(path, **options)
    rescue Errno::ENOENT
      nil
    end

    def self.text(path, **options)
      read(path, **options)
    rescue SystemCallError
      nil
    end

    def self.json(path)
      data = found(path, encoding: 'UTF-8')
      JSON.parse(data) if data
    end

    def self.replace(path, text)
      temp = "#{path}.tmp.#{$$}"
      write(temp, text)
      rename(temp, path)
    end

    def self.save(path, data)
      mkdir_p(File.dirname(path))
      replace(path, JSON.generate(data))
    end
  end
end
