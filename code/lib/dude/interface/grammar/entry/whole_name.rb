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
          FORK = Name::FORK

          def self.check(args, registry)
            name = args.first.to_s
            raise NoDude.named(name, registry) if missing?(name, registry)

            args
          end

          def self.missing?(name, registry)
            Name.good?(name) && name.include?(FORK) &&
              !Known.pool(registry).include?(name) &&
              !registry.restorable.include?(name)
          end

          private_class_method :missing?
        end
      end
    end
  end
end
