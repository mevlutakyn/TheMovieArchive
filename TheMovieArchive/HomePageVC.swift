

import UIKit

class HomePageVC: UIViewController ,UITableViewDelegate,UITableViewDataSource{
    
    
    @IBOutlet weak var tableView: UITableView!
    var nameArray=[String()]
    var imageArray = [String()]
    var commentArray = [String()]
    var voteArray = [Double()]
    var voteAvarage = Double()
    var movie = ""
    var image = ""
    var comment = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        getUrl()
        
    }
    
    func getUrl(){
        let url = URL(string: "https://api.themoviedb.org/3/movie/popular?api_key=2db1d3bd1c9ff447cb9d3643478fb203")
        
        let session = URLSession.shared
        let task = session.dataTask(with: url!) { data, response, error in
            if error != nil{
                let alert = UIAlertController(title: "Error", message: error?.localizedDescription, preferredStyle: UIAlertController.Style.alert)
                let action = UIAlertAction(title: "OK", style: UIAlertAction.Style.default)
                alert.addAction(action)
                self.present(alert, animated: true)
                
            }
            if data != nil {
                do {
                    let json = try JSONSerialization.jsonObject(with: data!, options: []) as! [String:Any]
                    DispatchQueue.main.async {
                        if let result = json["results"] as? [[String : Any]] {
                            
                            for movie in result {
                                if let name = movie["original_title"] as? String  {
                                    self.nameArray.append(name)
                                }
                                if let image = movie["poster_path"] as? String {
                                    self.imageArray.append(image)
                                    
                                }
                                if let comment = movie["overview"] as? String{
                                    self.commentArray.append(comment)
                                }
                                if let avarage = movie["vote_average"] as? Double {
                                    self.voteArray.append(avarage)
                                }
                            }
                            self.nameArray.removeFirst()
                            self.imageArray.removeFirst()
                            self.voteArray.removeFirst()
                            self.commentArray.removeFirst()
     
                        }
                        DispatchQueue.main.async {
                            self.tableView.reloadData()
                        }
                    }
                }
                catch{
                    print(error.localizedDescription)
                }
            }
            
        }
        task.resume()
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return nameArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! HomeCell
        cell.NameLabel.text = nameArray[indexPath.row]
        
        
     
        let baseURL = "https://image.tmdb.org/t/p/w500"
        let fullImageURL = baseURL + imageArray[indexPath.row]
        
     
        if let url = URL(string: fullImageURL) {
            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data, let originalImage = UIImage(data: data) {
                    DispatchQueue.main.async {
                        
                        let resizedImage = self.resizeImage(image: originalImage, targetSize: CGSize(width: 100, height: 150))
                       
                        cell.UserImageView.image = resizedImage
                    }
                }
            }.resume()
        }

        
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
       
            movie = nameArray[indexPath.row]
            image = imageArray[indexPath.row]
            comment = commentArray[indexPath.row]
            voteAvarage = voteArray[indexPath.row]
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
            
        
        
        }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if  segue.identifier == "toDetailsVC" {
            let destinationVC = segue.destination as! ViewController
            destinationVC.name = movie
            destinationVC.image = image
            destinationVC.comment = comment
            destinationVC.avarage = voteAvarage
           
            
        }
    }
    func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
            let size = image.size
            
            let widthRatio = targetSize.width / size.width
            let heightRatio = targetSize.height / size.height
            
         
            let scaleFactor = min(widthRatio, heightRatio)
            
            let newSize = CGSize(width: size.width * scaleFactor, height: size.height * scaleFactor)
            let rect = CGRect(origin: .zero, size: newSize)
            
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: rect)
            let newImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            
            return newImage!
        }
    
    
    }

        
        
    

