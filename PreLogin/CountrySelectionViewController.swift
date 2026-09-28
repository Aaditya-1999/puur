//
//  CountrySelectionViewController.swift
//  Puur
//
//  Created by Aashima Anand on 13/11/20.
//

import UIKit
import SKCountryPicker


//CountrySelectionViewController
class CountrySelectionViewController: UIViewController {
    //MARK: IBOUTLETS
    @IBOutlet weak var tablview: UITableView!
    //MARK: PROPERTIES
    let countries: [Country] = CountryManager.shared.allCountries(["India"])
    var completion: ((Country)->())?
    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tablview.round(radius: 8)
        tablview.delegate = self
        tablview.dataSource = self
        tablview.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tablview.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0)
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        self.dismiss(animated: true, completion: nil)
    }
    
    //MARK: PRIVATE FUNCTIONS
    //MARK: IBACTIONS
}
//MARK: EXTENSIONS
extension CountrySelectionViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return countries.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell")!
        cell.textLabel?.text = countries[indexPath.row].countryName
        cell.textLabel?.font = AppFonts.PlayfairDisplay_Medium.withSize(17)
        cell.imageView?.image = countries[indexPath.row].flag
        cell.separatorInset = .zero
        let height = 20
        let width = (height * 5/3)
        let itemSize = CGSize(width: width, height: height)

        UIGraphicsBeginImageContextWithOptions(itemSize, false, UIScreen.main.scale)
        let imageRect = CGRect.init(origin: CGPoint.zero, size: itemSize)
        cell.imageView?.image!.draw(in: imageRect)
        cell.imageView?.image! = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()

        cell.imageView?.contentMode = .scaleAspectFill
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        completion?(countries[indexPath.row])
        self.dismiss(animated: true, completion: nil)
    }
    
}

