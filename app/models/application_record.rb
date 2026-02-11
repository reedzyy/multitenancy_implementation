class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  connects_to database: { storage: :storage, main: :main, output: :output }

  self.default_role = :main
end
