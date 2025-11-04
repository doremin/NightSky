//
//  ViewController.swift
//  NightSky
//
//  Created by doremin on 11/4/25.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    override func loadView() {
        view = NightSkyView()
    }
}

