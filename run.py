
from flask import Flask, render_template, request, redirect, session, url_for
from flask_mysqldb import MySQL
from config import Config
import bcrypt

app = Flask(__name__)
app.config.from_object(Config)

mysql = MySQL(app)

# =====================================
# LOGIN
# =====================================

@app.route('/', methods=['GET', 'POST'])
def login():
    error = None

    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']

        cur = mysql.connection.cursor()
        cur.execute("SELECT * FROM users WHERE username = %s", (username,))
        user = cur.fetchone()
        cur.close()

        if user:
            stored_password = user['password_hash']

            if isinstance(stored_password, str):
                stored_password = stored_password.encode('utf-8')

            if bcrypt.checkpw(password.encode('utf-8'), stored_password):
                session['user_id'] = user['id']
                session['username'] = user['username']
                session['role'] = user['role']
                return redirect(url_for('dashboard'))
            else:
                error = "Password salah"


        else:
            error = "User tidak ditemukan"

    return render_template('login.html', error=error)


# =====================================
# DASHBOARD
# =====================================

@app.route('/dashboard')
def dashboard():
    if 'user_id' not in session:
        return redirect(url_for('login'))

    cur = mysql.connection.cursor()
    cur.execute("SELECT id, category_id, name, price, stock, image_path FROM products WHERE is_active=1")
    products = cur.fetchall()
    cur.close()

    return render_template(
        'dashboard.html',
        username=session['username'],
        products=products
    )



# =====================================
# LOGOUT
# =====================================

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('login'))


if __name__ == '__main__':
    app.run(debug=True)
