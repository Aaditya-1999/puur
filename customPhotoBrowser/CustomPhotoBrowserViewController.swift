//
//  CustomPhotoBrowserViewController.swift
//  Puur
//
//  Created by Admin on 17/01/23.
//

import UIKit
import AVKit
import AVFoundation


// Custom view controller for displaying a photo browser with a collection view
class CustomPhotoBrowserViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

    // MARK: - Properties

    var imageURLs: [String] = [] // Array of image URLs
    var initialContentOffset: CGFloat = 0.0
    var isDismissing: Bool = false
    var initialPosition: Int = 0

    // Collection view to display photos
    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        layout.minimumLineSpacing = 0

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.isPagingEnabled = true
        collectionView.register(PhotoCell.self, forCellWithReuseIdentifier: PhotoCell.reuseIdentifier)
        collectionView.backgroundColor = .black

        return collectionView
    }()

    // Close button to dismiss the photo browser
    lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("Close", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // Page control to indicate the current photo and total photos
    lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.currentPageIndicatorTintColor = .white
        pageControl.pageIndicatorTintColor = .gray
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        return pageControl
    }()

    // Label to display the current page number
    let currentPageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 10)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - View Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        // Add subviews
        view.addSubview(collectionView)
        collectionView.frame = view.bounds

        view.addSubview(closeButton)
        closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16).isActive = true
        closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16).isActive = true

        view.addSubview(currentPageLabel)
        currentPageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        currentPageLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16).isActive = true

        // Configure page control
        pageControl.numberOfPages = imageURLs.count
        currentPageLabel.text = "\(initialPosition + 1) / \(imageURLs.count)"

        // Scroll to the initial position
        let initialIndexPath = IndexPath(item: initialPosition, section: 0)
        collectionView.scrollToItem(at: initialIndexPath, at: .centeredHorizontally, animated: false)

        // Add a gesture recognizer to detect vertical swipe
        let swipeGesture = UIPanGestureRecognizer(target: self, action: #selector(handleSwipe))
        swipeGesture.delegate = self
        collectionView.addGestureRecognizer(swipeGesture)
    }

    // MARK: - Actions

    @objc func closeButtonTapped() {
        // Handle close button tap as needed, for example, dismiss the view controller
        dismiss(animated: true, completion: nil)
    }

    // MARK: - UICollectionViewDataSource

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return imageURLs.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCell.reuseIdentifier, for: indexPath) as! PhotoCell

        let imageURL = imageURLs[indexPath.item]
        cell.loadImage(from: imageURL)

        return cell
    }

    // MARK: - UIScrollViewDelegate

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        initialContentOffset = scrollView.contentOffset.y
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !isDismissing else { return }

        // Update page control based on the current scroll position
        let currentPage = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
        pageControl.currentPage = currentPage
        currentPageLabel.text = "\(currentPage + 1) / \(imageURLs.count)"

        // Check if the user is scrolling up or down
        let currentOffset = scrollView.contentOffset.y
        let yOffsetThreshold: CGFloat = 50.0

        if currentOffset > initialContentOffset + yOffsetThreshold || currentOffset < initialContentOffset - yOffsetThreshold {
            // User is scrolling down or up beyond the threshold, dismiss the view controller
            dismissWithAnimation()
        }
    }

    // MARK: - Gesture Handling

    @objc func handleSwipe(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: collectionView)

        switch gesture.state {
        case .began:
            initialContentOffset = collectionView.contentOffset.y
            isDismissing = true
        case .changed:
            let currentOffset = collectionView.contentOffset.y
            let yOffsetThreshold: CGFloat = 50.0

            if currentOffset > initialContentOffset + yOffsetThreshold || currentOffset < initialContentOffset - yOffsetThreshold {
                // Dismiss the view controller with animation if the user swipes vertically beyond the threshold
                dismissWithAnimation()
            } else {
                // Update content offset to allow normal horizontal scrolling
                collectionView.contentOffset.y = initialContentOffset - translation.y
            }
        default:
            isDismissing = false
        }
    }

    // Dismiss the view controller with fade-out animation
    func dismissWithAnimation() {
        UIView.animate(withDuration: 0.3, animations: {
            self.view.alpha = 0.0
        }) { _ in
            self.dismiss(animated: false, completion: nil)
        }
    }
}

// MARK: - UIGestureRecognizerDelegate

extension CustomPhotoBrowserViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

// MARK: - PhotoCell

// Custom UICollectionViewCell for displaying photos
class PhotoCell: UICollectionViewCell {
    static let reuseIdentifier = "PhotoCellReuseIdentifier"

    // Image view to display the photo
    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(imageView)
        setupConstraints()
    }

    // Required initializer for NSCoder
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Set up Auto Layout constraints
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    // Load image from a given URL using a custom method
    func loadImage(from urlString: String) {
        imageView.setImage_kf_loader(imageString: urlString, placeHolderImage: nil)
    }
}


class VideoCacheManager {
    static let shared = VideoCacheManager()
    private var cache = NSCache<NSString, AVPlayer>()

    private init() {
        // Set up cache configuration
        cache.countLimit = 100 // Example limit
        cache.totalCostLimit = 1024 * 1024 * 500 // Example limit: 500 MB
    }

    func loadVideo(with url: URL, completion: @escaping (AVPlayer?) -> Void) {
        let cacheKey = url.absoluteString as NSString

        // Check if player is already in cache
        if let cachedPlayer = cache.object(forKey: cacheKey) {
            cachedPlayer.seek(to: .zero) { _ in
                cachedPlayer.play()
                completion(cachedPlayer)
            }
            return
        }

        // Player not in cache, load it
        let asset = AVURLAsset(url: url)
        let keys = ["playable"]

        asset.loadValuesAsynchronously(forKeys: keys) { [weak self] in
            var error: NSError? = nil
            let status = asset.statusOfValue(forKey: "playable", error: &error)

            switch status {
            case .loaded:
                let playerItem = AVPlayerItem(asset: asset)
                // Create a new AVPlayer instance
                let player = AVPlayer(playerItem: playerItem)
                // Store player in cache
                self?.cache.setObject(player, forKey: cacheKey)
                // Play the video from the start
                player.seek(to: .zero) { _ in
                    player.play()
                    completion(player)
                }
            case .failed, .cancelled:
                print("Failed to load video:", error ?? "Unknown error")
                completion(nil)
            default:
                print("Unknown status:", status.rawValue)
                completion(nil)
            }
        }
    }
}



