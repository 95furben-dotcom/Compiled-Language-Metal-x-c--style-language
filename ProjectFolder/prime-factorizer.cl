static int main(){ 
    vector<int> a = PrimeFactorize(321);
    int sum = 1;
    print("Size: ", a.size());

    printf("Factors: [");
    for(int i = 0; i < a.size(); i++){
        printf(a[i]);
        if(i != a.size() - 1){
            printf(", ");
        }
        sum *= a[i];
    }
    print("]");
    print("Sum: ",sum);
}


static vector<int> PrimeFactorize(int x){
    vector<int> factors;
    while(x % 2 == 0){
        print("Found factor 2\n");
        x /= 2;
        factors.push_back(2);
    }

    while(x % 3 == 0){
        print("Fund factor 3\n");
        x /= 3;
        factors.push_back(3);
    }

    for(int i = 5; i <= x; i++){
        print("Testing value ",i);
        print("x: ",x);
        while(x % i == 0){
            print("x is divisible by ",i);
            factors.push_back(i);
            x /= i;
        }
        if(x == 1){
            break;
        }
    }
    if(x != 1) {
        print("Stopped after 1000 attempts, x is too big\n");
    }
    return factors;
}