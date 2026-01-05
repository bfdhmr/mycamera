import UIKit

class myhistoryphotocell:UICollectionViewCell{
    static var reuseldengitierString = "myhistoryphotocell"
    
    var cellImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill // 图片填充方式
        iv.clipsToBounds = true // 超出边界的部分裁剪
        iv.translatesAutoresizingMaskIntoConstraints = false // 关闭自动布局，用约束布局
        return iv
    }()
    
    var historydata:UILabel = UILabel()
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        // 将UIImageView添加到Cell的contentView
        contentView.addSubview(cellImageView)
        historydata.translatesAutoresizingMaskIntoConstraints = false
        historydata.backgroundColor = .clear
        historydata.textColor = .white
        contentView.addSubview(historydata)
        // 添加约束（让imageView铺满整个cell）
        NSLayoutConstraint.activate([
            cellImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cellImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cellImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cellImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        NSLayoutConstraint.activate([
            historydata.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            historydata.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            historydata.widthAnchor.constraint(equalToConstant: 50),
            historydata.heightAnchor.constraint(equalToConstant: 20)
        ])
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    
}

class MyhistoryphotoCollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    

    private var collectionView:UICollectionView!
    private var collectionViewLayout:UICollectionViewFlowLayout!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionViewLayout = UICollectionViewFlowLayout()
        
        // 设置滚动方向（默认是垂直方向）
        collectionViewLayout.scrollDirection = .vertical
        
        // 调整cell的外边距
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 90, left: 10, bottom: 10, right: 10) // section边缘与cell的间距
        collectionViewLayout.minimumLineSpacing = 10 // 同一行中相邻cell的垂直间距
        collectionViewLayout.minimumInteritemSpacing = 5 // 同一列中相邻cell的水平间距
        
        collectionView =  UICollectionView(frame: CGRect.zero, collectionViewLayout: collectionViewLayout)
        
        collectionView.delegate = self
        collectionView.dataSource = self
        
        collectionView.register(myhistoryphotocell.self, forCellWithReuseIdentifier: myhistoryphotocell.reuseldengitierString)
        
        collectionView.showsLargeContentViewer = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        
        
        
        view.addSubview(collectionView)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: view.frame.width/3-10, height: 284*2/3)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        var frame = view.bounds
        frame.origin.y = view.safeAreaInsets.top
        //frame.size.height -= frame.origin.y
        collectionView.frame = frame
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return photoview.myhistoryphotocount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: myhistoryphotocell.reuseldengitierString, for: indexPath) as! myhistoryphotocell
        //let count = photoview.myjson.count
        
        //if indexPath.item < count{
        print(photoview.myjson[photoview.myhistoryphotocount - 1 - indexPath.item ].photo)
        cell.cellImageView.image = UIImage(named: photoview.myjson[indexPath.item].photo)
        //print(Getjsontime(photoview.myjson[indexPath.item].date))
        cell.historydata.text = Getjsontime(photoview.myjson[photoview.myhistoryphotocount - 1 - indexPath.item].date)
        //}
        return cell
    }
    
}
