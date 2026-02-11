class BaseResource
  include Alba::Resource

  attribute :created_at do |record|
    record.created_at&.iso8601
  end

  attribute :updated_at do |record|
    record.updated_at&.iso8601
  end

  def self.fetch_field_association(attribute, field)
    attribute(attribute) do |record|
      record.send(attribute)&.send(field)
    end
  end

  def self.association_fields(attribute, fields:)
    attribute(attribute) do |record|
      association = record.send(attribute)
      fields.map { |field| { field => association&.send(field) } }.reduce(&:merge)
    end
  end

  def self.iso_date(field)
    attribute(field) do |record|
      record.send(field)&.iso8601
    end
  end

  def self.collection_array(attribute, fields: %w[id])
    attribute(attribute) do |record|
      (record.send(attribute) || [])&.map do |value|
        fields.map { |field| { field => value.send(field) } }.reduce(&:merge)
      end
    end
  end
end
