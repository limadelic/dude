require_relative 'rename'
require_relative '../roster/reader'
require_relative '../../terminal'
require_relative '../../files'

module Dude
  module Dudes
    module Moves
      class MvNames
        Reader = Dudes::Roster::Reader

        WHO = /\AYou are (?<name>.+?)(?<rest>\.|, a solo of [^\n]*\.)\n/
        LOCAL = /\A(?<locals>## Locals\n(?:(?!#).*\n)*)?# (?<name>.+)\n/
        FIRST = { 'CLAUDE.md' => WHO, 'CLAUDE.local.md' => LOCAL }

        def self.rename(dudes, name, registry, solos = {})
          rename = Rename.new(dudes, name, registry, solos: solos)
          shared = rename.shared_home?
          rename.write
          new(shared ? nil : home_of(name), dudes.first.name, name).call
        end

        def self.home_of(name)
          Reader.new.tap(&:load).roster.dig(
            name,
            'home'
          )
        end

        def self.removed_home(name)
          registry = Reader.new.tap(&:load)
          registry.removed_rows.dig(name, 'home')
        end

        def initialize(home, old, new)
          @home = home
          @old = old
          @new = new
        end

        def call
          FIRST.each_key { |file| retitle(file) } if @home
        end

        private

        def retitle(file)
          path = File.join(@home, file)
          return unless Files.exist?(path)

          change(path, file)
        rescue SystemCallError
          Terminal.puts "left: #{path}"
        end

        def change(path, file)
          text = Files.read(path, encoding: 'UTF-8')
          return Terminal.puts("left: #{path}") unless text.valid_encoding?

          changed = text.sub(FIRST[file]) { first_line(file, $~) }
          Files.write(path, changed) unless changed == text
        end

        def first_line(file, match)
          return match[0] unless match[:name] == @old
          return "#{match[:locals]}# #{@new}\n" if file == 'CLAUDE.local.md'

          "You are #{@new}#{match[:rest]}\n"
        end
      end
    end
  end
end
