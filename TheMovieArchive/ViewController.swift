

import UIKit
import CoreData

class ViewController: UIViewController {
    var comment = ""
    var name = ""
    var image = ""
    var avarage = Double()
    var nameArray = [String]()
    var commentArray = [String]()
    var imageArray = [String]()
    var voteArray = [Double]()
  

    @IBOutlet weak var likeButton: UIImageView!
    @IBOutlet weak var selectedAverage: UILabel!
    @IBOutlet weak var selectedComment: UILabel!
    @IBOutlet weak var selectedName: UILabel!
    @IBOutlet weak var selectedImage: UIImageView!
    
    override func viewDidLoad() {
       
        super.viewDidLoad()
        nameArray.append(name)
        likeButton.isUserInteractionEnabled = true
        let likeGr = UITapGestureRecognizer(target: self, action: #selector(likeButtonClicked))
        likeButton.addGestureRecognizer(likeGr)
        
        
       selectedComment.numberOfLines = 0
        selectedName.numberOfLines = 0


        selectedName.text = "Name: \(name)"
        selectedAverage.text = "Vote Average : \(String(avarage))"
        selectedComment.text = comment
        let baseURL = "https://image.tmdb.org/t/p/w500"
        let fullImageURL = baseURL + image
        
       
        if let url = URL(string: fullImageURL) {
            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        
                        self.selectedImage.image = image
                    }
                }
            }.resume()
        }
        
    }
    @objc func likeButtonClicked() {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Favorites")
        fetchRequest.returnsObjectsAsFaults = false
        
    
        do {
            let results = try context.fetch(fetchRequest)
            var alreadyExists = false
            
            
            for result in results as! [NSManagedObject] {
                if let existingName = result.value(forKey: "name") as? String, existingName == name {
                    alreadyExists = true
                    break
                }
            }
            
            if alreadyExists {
                
                let alert = UIAlertController(title: "Hata", message: "Bu film zaten favorilerde.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Tamam", style: .default))
                present(alert, animated: true, completion: nil)
            } else {
               
                let favorites = NSEntityDescription.insertNewObject(forEntityName: "Favorites", into: context)
                favorites.setValue(name, forKey: "name")
                favorites.setValue(comment, forKey: "comment")
                favorites.setValue(image, forKey: "image")
                favorites.setValue(avarage, forKey: "avarage")
                
                do {
                    try context.save()
                    print("Favorilere eklendi.")
                    
                    
                    nameArray.append(name)
                    commentArray.append(comment)
                    imageArray.append(image)
                    voteArray.append(avarage)
                } catch {
                    print("Favorilere eklenirken hata oluştu: \(error.localizedDescription)")
                }
            }
            
        } catch {
            print("Veri çekilirken hata oluştu: \(error.localizedDescription)")
        }
        
       
        performSegue(withIdentifier: "toFavoritesVC", sender: nil)
    }

    
    


 
    
}

