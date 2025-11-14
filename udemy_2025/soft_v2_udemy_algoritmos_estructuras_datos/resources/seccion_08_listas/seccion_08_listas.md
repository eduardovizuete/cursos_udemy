# Sección 8: Listas

## Codigo fuente

```c++
Lección "Listas, tipos y lógica"

void callMenuList() {



    int option;

    do {

        cout << endl << endl << "Manager of Shopping List:" << endl;

        cout << "1 - Show shopping list." << endl;

        cout << "2 - Add article." << endl;

        cout << "3 - remove article" << endl;

        cout << "4 - create default shopping list" << endl;

        cout << "5 - exit." << endl;

        cin >> option;

    } while (option < 1 || option > 5);



    switch (option) {

        case 1:

            showList(); break;

        case 2:

            addElementList(); break;

        case 3:

            RemoveElementList(); break;

        case 4:

            CreateList(); break;

        case 5:

            break;

    }

}





Lección "Implementación en código de una lista"

struct LIST{

    char product[15];

    int account;

    struct LIST *next;

};     

struct LIST* shoppinglist = NULL;



void showList() {



    struct LIST *item = shoppinglist;

    cout << endl << endl << "Shopping List:" << endl;



    for (int i = 1; item != NULL; i++) {

        cout << endl << endl << "Article " << i << " in shopping list:";

        cout << endl << item->product << " x" << item->account;

        item = item->next;

    }

}



struct ARTICLE element1;

strcpy_s(element1.producto,"mango"); element1.cantidad = 3; element1.next = NULL;

list = &element1;



struct ARTICLE element2;

strcpy_s(element2.producto, "champu"); element2.cantidad = 1; element2.next = NULL;

list->next = &element2;



...



list->next->next = &element3;

list->next->next->next = &element4;





Lección "Insertar elemento en la lista"

void insertElementList(char product[15], int account, int position) {



    struct LIST *article = new LIST[1];

    strcpy_s(article->product,name);

    article->account = account;

    article->next = NULL;



    struct LIST* item = new LIST[1];

    if (shoppinglist == NULL) shoppinglist = article;

    else {



        item = shoppinglist;

        bool added = false;

        while (added == false) {

            if (item->next == NULL) {

                item->next = article;

                added = true;

            }

            else item = item->next;

        }

    }

    article = NULL;

    delete[] article;

    item = NULL;

    delete[] item;

}



void addElementList() {

    char product[15];

    int account;

    int position;

    showList();

    cout << endl << "Other number to the end of the list: ";

    cout << endl << "Type the product you want to buy: ";

    cin >> product;

    cout << "Type the account: ";

    cin >> account;

    cout << "Type the position of the new product: ";

    cin >> position;



    insertElementList(product, account, position);

    callMenuList();

}



void createList() {



    char product[15];

    strcpy_s(product, "gel");

    insertElementList(product, 2,1);



    strcpy_s(product, "orange");

    insertElementList(product, 20,2);



    strcpy_s(product, "chocolate");

    insertElementList(product, 50,3);



    cout << endl << "Default articles added to shopping list." << endl;



    callMenuList();

}



Lección "Borrar elemento de una lista"

void removeElementList() {

    showList();



    int number;

    cout << "Type the number of the article you want to remove: ";

    cin >> number;



    if (number == 1 && shoppinglist != NULL) shoppinglist = shoppinglist->next;

    else{

        struct LIST* item = new LIST[1];

        item = shoppinglist;

        for (int i = 1; item; i++) {

            if (i == number-1) {

                if (item->next->next == NULL)item->next = NULL;

                else item->next = item->next->next;



                item = NULL;

                delete[] item;

            }

            if (item) item = item -> next;

        }

    }



    callMenuList();

}





Lección "BONUS: insertar elemento en una posición específica"

void insertElementList(char product[15], int account, int position) {



    struct LIST *article = new LIST[1];

    strcpy_s(article->product, product);

    article->account = account;

    article->next = NULL;



    struct LIST *item = new LIST[1];

    if (position == 1) {

        article->next = shoppinglist;

        shoppinglist = article;

    }

    else {

        item = shoppinglist;

        for (int i = 1;  item ; i++) {

            if (i == position - 1) break;

            item = item->next;

        }

        article->next = item->next;

        item->next = article;

    }



    article = NULL;

    delete[] article;

    item = NULL;

    delete[] item;

}



void addElementList() {



    char product[15];

    int account;

    int position;

    showList();



    cout << endl << "Other number to the end of the list: ";

    cout << endl << "Type the product you want to buy: ";

    cin >> product;

    cout << "Type the account: ";

    cin >> account;

    cout << "Type the position of the new product: ";

    cin >> position;



    insertElementList(product, account, position);

    callMenuList();

}


```

## Tarea

¿Recuerdas como quedó el motor de la agenda que habiamos creado en la tarea final de la sección de matrices?

Teniamos una matriz de 12 elementos que contenia un array con tantos elementos como días. Cada uno de esos "días", o elementos, tenía un puntero del tipo de struct que se usaría para crear una lista dinámica, y empezó apuntando a NULL



Ahora solo hay que darle cuerpo al motor!

Desarrolla un menu igual que el que hemos creado en el ejemplo de la lista de la compra, que permite añadir, listar y eliminar tareas para cierto día especifico que tendra que ser introducido tras pedir el día y el mes. El mes indicara el primer indice de nuestra matriz y el día el segundo indice, algo así

calendar[month][day]



¿Te das cuenta que con este ejercicio no solo administrarías una lista, sino 365 listas dinámicas???? No te parece increible????? Me da una increible satisfacción saber que son capaces, solo tienen que hacer algunos ajustes en nuestro código para adaptarlo a esta nueva situación que les planteo :)

Comparte el código que desarrollaste

En este caso te voy a dejar a ti que publiques el código que has escrito, yo ya te he compartido el codigo para cada funcionalidad con un ejemplo práctica que seguro sabrás como adaptar :)
Recuerda que el código del motor es este

//UNA PISTA: la declaracion del tipo de struct SCHEDULE, tendras que sacarla de esa funciona y ponerla como globlal para poder hacer uso de ella, asi como calendar que servira de matriz global tambien :)

``` C++
void calendar() {



    struct SCHEDULE {

        char task[50];

        struct SCHEDULE* next;

    };

   

    struct SCHEDULE***calendar = new struct SCHEDULE**[12];

   



    int nDays;

    for (int i = 0; i < 12; i++) {

        switch (i) {

            case 1: case 3:  case 5: case 7: case 8: case 10: case 12 : nDays = 31; break;

            case 4: case 6: case 9:  case 11: nDays = 30; break;

            default: nDays = 28;

        }

        calendar[i] = new struct SCHEDULE*[nDays];

       

        for (int j = 0; j < nDays; j++) calendar[i][j] = NULL;



    }

}
```

## Referencias
