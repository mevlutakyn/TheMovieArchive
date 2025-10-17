

import UIKit
import CoreData

class FavoritesVC: UIViewController , UITableViewDelegate, UITableViewDataSource {
    
    var imageArray = [String]()
    
    var nameArray = [String]()
    var commentArray = [String]()
    var voteArray = [Double]()
    var movie = ""
    var image = ""
    var comment = ""
    var voteAvarage = Double()
    
    
    
    
    @IBOutlet weak var tableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        getData()
        
        //getUrl()
       // deleteAllData(entityName: "Favorites")
        
        
        
    }
    func getData() {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Favorites")
        
        do {
            let results = try context.fetch(request)
            if results.count > 0 {
                for result in results as! [NSManagedObject] {
                    if let movie = result.value(forKey: "name") as? String {
                        nameArray.append(movie)
                    }
                    if let comment = result.value(forKey: "comment") as? String {
                        commentArray.append(comment)
                    }
                    if let voteAverage = result.value(forKey: "avarage") as? Double {
                        voteArray.append(voteAverage)
                    }
                    if let image = result.value(forKey: "image") as? String {
                        imageArray.append(image)
                    }
                }
            }
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        } catch {
            print("Error fetching data: \(error.localizedDescription)")
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return nameArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text  = nameArray[indexPath.row]
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        movie = nameArray[indexPath.row]
        comment = commentArray[indexPath.row]
        voteAvarage = voteArray[indexPath.row]
        image = imageArray[indexPath.row]
        performSegue(withIdentifier: "detailsVC", sender: nil)
        
        
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if  segue.identifier == "detailsVC" {
            let destinationVC = segue.destination as! ViewController
            destinationVC.name = movie
            destinationVC.image = image
            destinationVC.comment = comment
            destinationVC.avarage = voteAvarage
            
            
        }
    }
    
    
    func deleteAllData(entityName: String) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        
        // Silme isteği oluştur
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            // Silme işlemini gerçekleştir
            try context.execute(deleteRequest)
            try context.save()
            print("\(entityName) tüm veriler silindi.")
        } catch let error as NSError {
            print("Hata: \(error.localizedDescription)")
        }
    }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext
            let request = NSFetchRequest<NSManagedObject>(entityName: "Favorites")
            
            // Verileri fetch et
            do {
                let results = try context.fetch(request)
                
                // Silinecek öğeyi bul
                let nameToDelete = nameArray[indexPath.row]
                
                // Core Data'daki nesnelerle eşleşen öğeyi bul
                for result in results {
                    if let name = result.value(forKey: "name") as? String {
                        if name == nameToDelete {
                            // Eşleşen nesneyi sil
                            context.delete(result)
                            
                            // Dizilerden de ilgili verileri sil
                            nameArray.remove(at: indexPath.row)
                            commentArray.remove(at: indexPath.row)
                            imageArray.remove(at: indexPath.row)
                            voteArray.remove(at: indexPath.row)
                            
                            // Veritabanındaki değişiklikleri kaydet
                            try context.save()
                            break
                        }
                    }
                }
                
                // Tabloyu güncelle
                tableView.deleteRows(at: [indexPath], with: .automatic)
            } catch {
                print("Hata: \(error.localizedDescription)")
            }
        }
    }


}
