import sys
from PyQt5.QtWidgets import QApplication, QMainWindow

class MyApp(QMainWindow):
    def __init__(self, argv):
        super().__init__()

        self.setWindowTitle("Hello World!")

app = QApplication(sys.argv)
window = MyApp(sys.argv)
window.show()
app.exec()
