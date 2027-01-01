require 'digest'
require 'forwardable'
require 'json'
require 'fileutils'
require_relative 'clock'

module Dude
  module Files
    include File::Constants
    extend SingleForwardable
    SHA1 = Digest::SHA1
    Broken = JSON::ParserError
    Refused = Errno::EACCES
    Gone = Errno::ENOENT

    def_delegators :File,
      :read, :binread, :readlines, :foreach, :open,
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

    def self.found(path, **options)
      read(path, **options)
    rescue Errno::ENOENT
      nil
    end

    def self.head(path)
      open(path) { _1.gets }
    rescue SystemCallError
      nil
    end

    def self.text(path, **options)
      read(path, **options)
    rescue SystemCallError
      nil
    end

    def self.real(path)
      realpath(path)
    rescue SystemCallError
      nil
    end

    def self.json(path)
      data = found(path, encoding: 'UTF-8')
      JSON.parse(data) if data
    end

    def self.write(path, text, **options)
      return File.write(path, text, **options) if options.any? || !file?(path)

      target = realpath(path)
      raise Refused, path unless writable?(target)
      return File.write(path, text) unless writable?(File.dirname(target))

      swap(target, text, stat(target).mode & 07777)
    end

    def self.swap(path, text, mode)
      require_relative 'shell'
      temp = "#{path}.tmp.#{Shell.pid}"
      write(temp, text, **(mode ? { perm: mode } : {}))
      chmod(mode, temp) if mode
      rename(temp, path)
    end

    def self.append(path, text) = File.write(path, text, mode: 'a')

    def self.replace(path, text) = swap(path, text, nil)

    def self.save(path, data)
      mkdir_p(File.dirname(path))
      replace(path, JSON.generate(data))
    end

    def self.data(text)
      JSON.parse(text) if text
    rescue JSON::ParserError
      nil
    end

    def self.digest(text) = SHA1.hexdigest(text)

    def self.entries(dir)
      children(dir)
    rescue Errno::ENOENT
      []
    end

    def self.seen(path)
      stat(path)
    rescue Errno::ENOENT
      nil
    end

    def self.all(pattern)
      Dir.glob(pattern, FNM_DOTMATCH)
    end

    def self.open_lock(path, &)
      open(path, RDWR | CREAT, &)
    end

    def self.lock(file)
      file.flock(LOCK_EX)
    end

    def self.try_lock(file)
      file.flock(LOCK_EX | LOCK_NB)
    end

    def self.lock_within(file, secs)
      Clock.timeout(secs) { file.flock(LOCK_EX) }
    rescue Timeout::Error, SystemCallError
      nil
    end
  end
end
