require_relative '../../../dudes/no_dude'
require_relative '../../../dudes/lists/known'
require_relative '../name'

module Dude
  module Interface
    module Grammar
      module Entry
        module WholeName
          NoDude = Dudes::NoDude
          Known = Dudes::Lists::Known
          MARK = Name::MARK

          def self.check(args, registry)
            name = named(args)
            raise NoDude.named(name, registry) if missing?(name, registry)

            args
          end

          def self.named(args)
            return args.first(3).join(' ') if args[1] == MARK.strip

            args.first.to_s
          end

          def self.missing?(name, registry)
            Name.good?(name) && name.include?(MARK) &&
              !registry.known.include?(name) &&
              !registry.restorable.include?(name) &&
              !Known.pool(registry).include?(name)
          end

          private_class_method :named, :missing?
        end
      end
    end
  end
end
