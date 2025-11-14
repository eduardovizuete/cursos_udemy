# Sección 10: Pilas

## Codigo fuente

```c++
Lección "Lógica de una pila"

struct STOCK {

    int serialnumber;

    struct STOCK* next;

};     

struct STOCK* cheese = NULL;



void callMenuStack() {



    int option;

    do {

        cout << endl << endl << "Manager of stock:" << endl;

        cout << "1 - show products." << endl;

        cout << "2 - add products." << endl;

        cout << "3 - remove products." << endl;

        cout << "4 - exit." << endl;

        cout << "Type the option: ";

        cin >> option;

    } while (option < 0 || option > 4);



    switch (option) {

    case 1: showStack(); break;

    case 2: addElementStack(); break;

    case 3: removeElementStack(); break;

    case 4: break;

    }

}



Lección "Implementación en código de una pila (insercion y recorrido de elementos)"

void showStack() {



    cout << endl << "Report of products in stock" << endl;

    cout << endl << "CHEESE: ";



    struct STOCK* aux;

    aux = cheese;



    while (aux) {

        cout << endl << "Seriel number : " << aux->serialnumber;

        aux = aux->next;

    }

    callMenuStack();

}



void addElementStack() {



    int account;

    cout << "How much unities of cheese do you want to add?: ";

    cin >> account;



    for (int i = 0; i < account; i++) {



        struct STOCK* unity = new STOCK[1];

        unity->serialnumber = rand() % 1000;



        if (cheese == NULL) {

            cheese = unity;

            unity->next = NULL;

        }

        else {

            unity->next = cheese;

            cheese = unity;

        }

    }

    callMenuStack();

}





Lección "Eliminar elemento y RETO"

void removeElementStack() {



    int account;

    cout << "How much unities of cheese do you want to remove?: ";

    cin >> account;



    struct STOCK* aux = cheese;



    for (int i = 0; i < account; i++) {

        if (aux == NULL) cout << endl << "Stock of cheese is empty" << endl;

        else {

            cheese = cheese->next;

            delete aux;

            aux = cheese;

        }

    }

    callMenuStack();

}

```

## Tarea

Para este caso tenemos que pensar que en el supermercado el numero de elementos exhibido es variable, a diferencia del numero de cajas que es fijo, a no ser que hubiera obras y reformas en el supermercado para añadir/quitar mas cajas de cobro, cosa bastante extraña.

Sin embargo, en esta situación, un supermercado puede tener hoy X diferentes productos y mañana cambiar ofrecer más o menos articulos. ¿Como controlariamos entnces los articulos que están en las estanterías ante los clientes??

En primer lugar tendriamos que tener una LISTA para tener todos los articulos que hay ofrecidos. Esa lista tendría la siguiente estructura

struct STOCK{

    char article[25];

    struct STOCK *next;

    struct STACK *managementArticle;

}

¿notas el matiz??

con el puntero  struct STOCK *next controlamos todos los articulos del supermercado enlazados en esta lista, de manera que podemos ofrecer X o Y numero de productos diferentes

PERO en cada elemento de esta lista, en cada dato de tipo struct STOCK, tendremos un puntero struct STACK *managementArticle de tipo STACK, este puntero es el que, incialmente apuntaria a NULL, y tendria el control de la pila de articulos que hay ofrecidos para el cliente con sus codigos de barra como hemos hecho en el desarrollo de la sección

--- 

Indica en qué lenguaje lo has desarrollado y comparte el código. En caso de no haber podido desarrollarlo puedes compartirlo resuelto en pseudocódigo

La resolución de este ejercicio consiste en saber diferenciar el uso de cada puntero, uno con el que avanzamos entre articulos para poder llevar control de todos los productos exhibidos y otro para llevar control de cada uno de ellos



¿Has pensando que al combiar una lista con pilas para esta situación podrias añadir un aritculo nuevo al stock del supermercado sin problema? ¿O que podrías mostrar todas las unidades de cada articulo que haya en el supermercado? ¿Te das cuenta del poder de estas estructuras de datos?

## Referencias
