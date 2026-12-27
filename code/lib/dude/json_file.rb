require 'json'
require 'fileutils'

module Dude
  class JsonFile
    def initialize(path)
      @path = path
    end

    def read
      File.exist?(@path) ? JSON.parse(File.read(@path, encoding: 'UTF-8')) : nil
    end

    def write(data)
      temp_path = "#{@path}.tmp.#{$$}"

      FileUtils.mkdir_p(File.dirname(@path))
      File.write(temp_path, JSON.generate(data))
      File.rename(temp_path, @path)
    end
  end
end
