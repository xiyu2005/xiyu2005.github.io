getchar, putchar
```cpp
char str[5][5];
for(int i=0;i<3;i++){
	for(int j=0;j<3;j++){
		str[i][j] = getchar();
	}
	getchar();//吸收换行符
}

for(int i=0;i<3;i++){
	for(int j=0;j<3;j++){
		putchar(str[i][j]);
	}
	putchar('\n');
}


```
