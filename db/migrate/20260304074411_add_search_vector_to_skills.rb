class AddSearchVectorToSkills < ActiveRecord::Migration[7.2]
  def up
    add_column :skills, :search_vector, :tsvector
    add_index :skills, :search_vector, using: :gin

    execute <<-SQL
      CREATE OR REPLACE FUNCTION skills_search_vector_trigger() RETURNS trigger AS $$
      BEGIN
        NEW.search_vector :=
          setweight(to_tsvector('simple', coalesce(NEW.slug, '')), 'A') ||
          setweight(to_tsvector('simple', coalesce(NEW.name, '')), 'A') ||
          setweight(to_tsvector('simple', coalesce(NEW.description, '')), 'B');
        RETURN NEW;
      END
      $$ LANGUAGE plpgsql;

      CREATE TRIGGER skills_search_vector_update
        BEFORE INSERT OR UPDATE ON skills
        FOR EACH ROW EXECUTE FUNCTION skills_search_vector_trigger();
    SQL
  end

  def down
    execute <<-SQL
      DROP TRIGGER IF EXISTS skills_search_vector_update ON skills;
      DROP FUNCTION IF EXISTS skills_search_vector_trigger();
    SQL

    remove_index :skills, :search_vector
    remove_column :skills, :search_vector
  end
end
