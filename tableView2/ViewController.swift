//
//  ViewController.swift
//  tableView2
//
//  Created by Mark on 20.01.2026.
//
import UIKit

class ViewController: UIViewController {

    // 1. Массив данных с цветами
    var arrayColor: [UIColor] = []
    
    // 2. Создаем таблицу
    lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped) // frame - размещение, style - стиль таблицы
        table.dataSource = self
        table.delegate = self // Важно: устанавливаем делегата для обработки нажатий
        table.rowHeight = 150 // высота ячейки
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        return table
    }()
    
    // 3. Создаем кнопку
    lazy var btn: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("random", for: .normal) // устанавливаем текст и в каком состоянии будет отображаться
        button.setTitleColor(.black, for: .normal) // устанавливаем цвет тексат
        button.layer.cornerRadius = 10 // устанваливаем края кнопки
        button.backgroundColor = .green // красим кнопку в цвет
        // Добавляем действие обновления
        button.addTarget(self, action: #selector(refreshColors), for: .touchUpInside)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white // красим сам экран
        
        title = "Цвета" // Заголовок для навигации
        
        generateColors() // Заполняем массив при старте
        setupLayout() // добавление и размещение таблицы и кнопки
    }

    func generateColors() {
        arrayColor = (0..<20).map { _ in // map функция высшего порядка она берет каждый элемент и преобразует в то, что мы напищем в фигурных скобках
            UIColor(red: .random(in: 0...1), green: .random(in: 0...1), blue: .random(in: 0...1), alpha: 1) // alpha - означает, что цвет не будет прозрачным
            // В UIKit значения этих каналов принимают дробные числа от 0.0 (отсутствие цвета) до 1.0 (максимальная яркость).
            // .random(in: 0...1): это встроенный метод Swift, который при каждом вызове выдает случайное число (например, 0.245 или 0.881).
        }
    }

    @objc func refreshColors() {
        generateColors()
        tableView.reloadData() // Обновляем таблицу
    }

    func setupLayout() {
        view.addSubview(btn) // добавялем кнопку
        view.addSubview(tableView) // добавялем таблицу
        
        // Устанавливаем координаты
        btn.frame = CGRect(x: (view.frame.width - 130) / 2, y: 100, width: 130, height: 50) // кнопки координаты
        tableView.frame = CGRect(x: 0, y: 160, width: view.frame.width, height: view.frame.height - 160) // координаты табоицы
    }
}

extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { // возвраащет количевство столбцов
        return arrayColor.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { // какой должна быть сама ячейка
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) /* dequeueReusableCell: Это критически важный момент для производительности. Если в таблице 1000 строк, iPhone не создает 1000 объектов (это бы забило память).
        Вместо этого он создает только 7-10 ячеек (те, что видны на экране). Когда ячейка уходит вверх, она попадает в «корзину» (очередь), и этот метод достает её оттуда, чтобы использовать заново для новой строки снизу.
        withIdentifier: "cell": Это «метка», по которой таблица понимает, какой тип ячейки ей достать из корзины (мы регистрировали этот ID в viewDidLoad).*/
        
        cell.contentView.backgroundColor = arrayColor[indexPath.row] // покраска ячейки, мы берем номер строки [indexPatch.row] и лезем в наш массив с цветом по тому же индексу
        cell.selectionStyle = .none // По умолчанию, когда вы нажимаете на ячейку в UIKit, она становится серой.
                                    //.none отключает это серое мигание, чтобы пользователь видел только чистый цвет ячейки при нажатии
        return cell
    }
}


extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { /* Метод didSelectRowAt
                                                                                     Этот метод — стандартный «слушатель» нажатий в UIKit.
                                                                                     Он срабатывает автоматически, когда палец пользователя касается ячейки.
                                                                                     indexPath: сообщает нам номер нажатой строки. */
        // Создаем второй экран
        let detailVC = UIViewController() // новый экран создаем
        let color = arrayColor[indexPath.row] // берем цвет из массива по номеру нажатой строки
        detailVC.view.backgroundColor = color // красим фон нового экрана в этот цвет
        
        // ПЕРЕХОД 
        if let navigationController = self.navigationController { /*
                                                                   self.navigationController: это опциональное свойство. Если вы в SceneDelegate не обернули ваш главный экран в UINavigationController, то это свойство будет равно nil (пустоте).
                                                                   pushViewController: добавляет новый экран в стопку (стек) и показывает его с анимацией. При этом автоматически появится кнопка «Назад».
                                                                   Если навигатора нет (например, вы забыли его настроить), код не «сломается». Программа выполнит блок else и покажет экран методом present — это модальное окно, которое выезжает снизу вверх.
                                                                    
                                                                   **** У меня нет навигатора, так как Я не понял как его настроить и по сути у мея просто выезжает окно 
                                                                   */
            navigationController.pushViewController(detailVC, animated: true)
        } else {
            // Если перехода нет, значит вы не добавили UINavigationController
            print("Ошибка: Контроллер не обернут в UINavigationController")
            
            // Запасной вариант показа (модально), если навигация не настроена
            present(detailVC, animated: true)
        }
    }
}
