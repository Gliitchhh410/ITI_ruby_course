namespace :articles do
  desc "Remove Frequently reported tasks"
  task destroy_reported: :environment do
    articles_to_delete = Article.where("reports_count >= 6")
    count = articles_to_delete.count
    articles_to_delete.destroy_all
    puts "[#{Time.current}] Destroyed #{count} highly reported articles."
  end
end
