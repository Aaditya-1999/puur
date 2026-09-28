//
//  WebViewVC.swift
//  Puur
//
//  Created by Admin on 15/01/21.
//

import UIKit
import WebKit

class WebViewVC: BaseVC {
    
    //MARK:- IBOutlets
    //===================
    @IBOutlet weak var webView: WKWebView!
    
    // MARK: - Variables
    //===========================
    var webViewType: WebViewType = .terms
    
    // MARK: - Lifecycle
    //===========================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    //MARK:- IBActions
    @IBAction func backBtnTapped(_ sender: UIButton) { 
        self.pop()
    }
}

// MARK: - Extension for functions
//====================================
extension WebViewVC {
    
    private func initialSetup() {
        guard let url = self.webViewType.url else { return }
        let myRequest = URLRequest(url: url)
        webView.load(myRequest)
    }
    
}
