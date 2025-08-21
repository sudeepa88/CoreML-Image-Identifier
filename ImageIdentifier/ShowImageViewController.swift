//
//  ShowImageViewController.swift
//  ImageIdentifier
//
//  Created by Sudeepa Pal on 21/08/25.
//

import UIKit
import CoreML
import Vision


class ShowImageViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    private let cameraButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("📷 Camera", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.backgroundColor = UIColor.systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let cameraLabel: UILabel = {
        let label = UILabel()
        label.text = "Take a Photo"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .darkGray
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let imageView: UIImageView = {
        let imgView = UIImageView()
        imgView.contentMode = .scaleAspectFit
        imgView.backgroundColor = UIColor.white
        imgView.translatesAutoresizingMaskIntoConstraints = false
        return imgView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        view.addSubview(cameraButton)
        view.addSubview(cameraLabel)
        view.addSubview(imageView)
        
        setupConstraints()
        
        cameraButton.addTarget(self, action: #selector(openCamera), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Camera Button
            cameraButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            cameraButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cameraButton.heightAnchor.constraint(equalToConstant: 44),
            cameraButton.widthAnchor.constraint(equalToConstant: 150),
            
            // Label beside button
            cameraLabel.centerYAnchor.constraint(equalTo: cameraButton.centerYAnchor),
            cameraLabel.leadingAnchor.constraint(equalTo: cameraButton.trailingAnchor, constant: 12),
            
            // ImageView fills below
            imageView.topAnchor.constraint(equalTo: cameraButton.bottomAnchor, constant: 10),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = .camera
            picker.allowsEditing = false
            present(picker, animated: true, completion: nil)
        } else {
            let alert = UIAlertController(title: "Camera Not Available",
                                          message: "This device has no camera.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
    
    // MARK: - UIImagePickerControllerDelegate
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let pickedImage = info[.originalImage] as? UIImage {
            imageView.image = pickedImage
                //Coverting it into CIImage
            guard let ciimage = CIImage(image: pickedImage) else {
                fatalError("Not able to convert it into CIImage")
            }
            
            //Let work with CIImage
            
            detectImg(image: ciimage)
            
            
        }
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
    
    
// MARK: Image Detection is ON
    func detectImg(image: CIImage) {
        guard let model = try? VNCoreMLModel(for: Inceptionv3().model) else {
            fatalError("Loading Core ML model failure")
        }
        
        let request = VNCoreMLRequest(model: model) { (request, error) in
            guard let results = request.results as? [VNClassificationObservation],
                  let topResult = results.first else {
                print("No results.")
                return
            }
            
            // Print top 3 for debugging
            for classification in results.prefix(3) {
                print("\(classification.identifier) - \(classification.confidence * 100)%")
            }
            
            // ✅ Update UI with the top result (on main thread)
            DispatchQueue.main.async {
                self.cameraLabel.text = "\(topResult.identifier)"
            }
        }
        
        request.imageCropAndScaleOption = .centerCrop
        
        let handler = VNImageRequestHandler(ciImage: image)
        
        do {
            try handler.perform([request])
        } catch {
            print("Error performing detection: \(error)")
        }
    }
 

    
}







