require_relative 'home'
require_relative 'rename'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    class MvNames
      def self.rename(dudes, name, registry)
        dude = dudes.first
        Rename.new(dudes, name, registry).write
        new(home_of(name), dude.name, name, dude.dom).call
      end

      def self.home_of(name)
        Dude::Transcript::DudeRegistry.new.tap(&:load).roster.dig(name, 'home')
      end

      def initialize(home, old, new, dom)
        @home = home
        @old = old
        @new = new
        @dom = dom
      end

      def call
        was.each_key { |file| retitle(file) } if @home
      end

      private

      def was = @was ||= Home.files(@old, @dom)

      def now = @now ||= Home.files(@new, @dom)

      def retitle(file)
        path = File.join(@home, file)
        lines = File.readlines(path) if File.exist?(path)
        return unless lines&.first == was[file].lines.first

        lines[0] = now[file].lines.first
        File.write(path, lines.join)
      end
    end
  end
end
