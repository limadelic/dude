require 'fileutils'
require 'json'
require 'tmpdir'
require_relative 'shape'

module Dude
  module Dudes
    class Roster
      class Store
        def initialize(path)
          @path = path
        end

        def read
          Shape.new(JSON.load_file(@path)).call
        rescue Errno::ENOENT
          { 'doms' => {}, 'silos' => {} }
        end

        def save(data)
          FileUtils.mkdir_p(File.dirname(@path))
          temp = "#{@path}.tmp.#{$$}"
          File.write(temp, JSON.pretty_generate(data))
          File.rename(temp, @path)
        end

        def discard = FileUtils.mv(@path, Dir.mktmpdir)
      end
    end
  end
end
