require_relative '../store'
require_relative '../folder'
require_relative 'place'
require_relative 'relabel'
require_relative '../../roster'
require_relative 'pointing'
require_relative '../../../env'
require_relative '../../../files'
require_relative '../../../refusal'
require_relative '../../../terminal'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Point
          Roster = Dudes::Roster
          MV = %w[dom mv].freeze

          def self.form(args)
            name, path = words(args)
            [name, path] if path && path != 'dom'
          end

          def self.words(args)
            return ['dude', args[2]] if args.size == 3 && args[0, 2] == MV
            return unless args.size == 4 && args[0] == 'dom'

            [args[1], args[3]] if args[2] == 'mv' && path?(args[3])
          end

          def self.path?(word) = word.include?('/') || word == '~'

          def initialize(
            name, path, registry, folder = Folder.new, roster = Roster.new
          )
            @name = name
            @path = path
            @registry = registry
            @folder = folder
            @roster = roster
          end

          def call
            store.open!(@name)
            dir = folder_of
            from = was(dir)
            point(from, dir)
            say(from, dir)
          end

          private

          def store = Store.new(@registry)

          def row = store.load.find { _1['name'] == @name }

          def was(dir)
            link = @folder.target(@name)
            return row['path'] unless link

            from = relative?(link) ? @folder.real(@name) || link : link
            from == dir ? row['path'] : from
          end

          def relative?(link) = !link.start_with?('/')

          def pointed?(dir)
            row['path'] == dir && @folder.pointing?(@name, dir)
          end

          def say(from, dir)
            line = "moved #{@name}: #{Env.tilde(from)} → #{Env.tilde(dir)}"
            Terminal.puts line
          end

          def folder_of
            real = Files.real(Env.expand(@path))
            return real if real && Files.directory?(real)

            raise Refusal, "no folder at #{Env.tilde(Env.expand(@path))}"
          end

          def point(from, dir)
            return refuse(dir) if pointed?(dir)
            return stranded(dir) if stranded?(dir)

            @folder.point(@name, dir)
            forks = Relabel.new(@name, @folder, store).call(from, dir)
            [@name, *forks].each { @roster.point('doms', _1, dir, homes(_1)) }
          end

          def homes(dom)
            Pointing.new(@roster.rows, @registry).homes(dom)
          end

          def refuse(dir)
            raise Refusal, "dom #{@name} is in #{Env.tilde(dir)} already"
          end

          def stranded?(dir) = Place.home?(dir) && !labeled?

          def labeled?
            label = row['label']
            label && File.basename(label) != @name
          end

          def stranded(dir)
            raise Refusal, "dom #{@name} can not move to #{Env.tilde(dir)}, " \
                           'its dudes would not start there'
          end
        end
      end
    end
  end
end
