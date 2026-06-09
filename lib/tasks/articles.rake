namespace :articles do
  desc "Remove articles that have been reported 6 or more times"
  task cleanup: :environment do
    articles_to_delete = Article.where('reports_count >= ?', 6)
    count = articles_to_delete.count

    articles_to_delete.destroy_all

    puts "Cleanup complete: Deleted #{count} heavily reported articles."
  end
end