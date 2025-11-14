# Sección 4: Estructura de Datos Estáticas y Dinámicas: Arrays

## Codigo fuente

    ```c++
        Lección "Arrays Estáticos"

        void showItems() {

            int train[6];

            train[0] = 10;

            train[1] = 20;

            train[2] = 30;

            train[3] = 40;

            train[4] = 50;

            train[5] = 60;

            for (int i = 0; i < 6; i++) {

                cout << "In the position " << i << " the value is " << train[i] << endl;

            }

            int array[5] = { 3, 6, 1, -8, 2 };

            for (int i = 0; i < 5; i++) cout << "The item " << i << " is " << array[i] << endl;

        }



        void searchItem() {

            int array[5] = { 3, 6, 1, -8, 2 };

            int target = -8;

            for (int i = 0; i < 6; i++) {

                if (target == array[i]) cout << "eureka!! in position " << i << endl;

            }

        }



        Lección "Arrays Dinámicos"

        void dinamicArray() {

            int size;

            cout << "\nSay me the number of elements in the array: ";

            cin >> size;

            int *array = new int[size];



            for (int i = 0; i < size; i++) {

                cout << "\nSay me the value of the element " << i << " : ";

                cin >> array[i];

            }



            for (int i = 0; i < size; i++) {

                cout << "In the position " << i << " the value is " << array[i] << endl;

            }

        }



        Lección "Cadenas de Caracteres"

        void checkPal(char *string) {

            bool pal = true;

            for (int i = 0; i < strlen(string) / 2 && pal; i++) {

                if (string[i] != string[strlen(string)-i-1])

                    pal = false;

            }

            if (pal) cout << endl << string <<  " is pal" << endl;

            else cout << endl << string << " is not pal" << endl;

        }



        void strings() {

            char name[] = "Jose Javier";

            cout << name << endl;

            cout << strlen(name) << endl;

            _strlwr_s(name);

            cout << name << endl;

            cout << _strrev(name);

            char string[] = "allivessevilla";

            checkPal(string);

        }

    ```

## Tarea

En esta sección te planteare un reto múltiple para que practicas haciendo tu propio código
Debes recorrer un array con números decimales y al finalizar mostrar por pantalla los siguientes datos
- El número mayor encontrado en el array
- El número menor encontrado en el array
- El valor promedio de entre los números de todo el array
CONDICION OBLIGATORIA: Todo esto debe hacerse con único bucle for

¿Con qué lenguaje de programacion lo has hecho?

c++

Comparte tu código. Si al momento de desarrollar tu ejercicio tu código fallaba al encontrar el mayor o menor o el promedio comenta qué fallo tenías, qué hiciste para identificarlo y cómo lo resolviste

``` C++
#include <iostream>

using namespace std;



int main()

{

    int length;

    cout << "Inserta el largo del array: ";

    cin >> length;

    float* decimal_array = new float[length];

    float maxNum = 0;

    float minNum = 0;

    float total = 0;

   

    for (int i = 0; i < length; i++)

    {

        cin >> decimal_array[i];

    }

    for (int i = 0; i < length; i++)

    {

        total += decimal_array[i];

        if (i == 0) {

            maxNum = decimal_array[i];

            minNum = decimal_array[i];

        }

        else {

            if (decimal_array[i] > maxNum)

            {

                maxNum = decimal_array[i];

            }

            else if (decimal_array[i] < maxNum)

            {

                minNum = decimal_array[i];

            }

        }

    }

    float promedio = total / length;



    cout << "numero mas alto es: " << maxNum << endl;

    cout << "numero menor es: " << minNum << endl;

    cout << "promedio es: " << promedio << endl;

}

```
